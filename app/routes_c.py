from datetime import date
from decimal import Decimal, InvalidOperation
from flask import abort, flash, redirect, render_template, request, session, url_for
from app.db import query_all, query_one, execute, DatabaseError
from app.routing import add_route

LEVELS = ('Beginner', 'Intermediate', 'Advanced', 'Expert')

def positive_money(value):
    try:
        n = Decimal(value)
        if not n.is_finite() or not 0 < n <= Decimal('99999999.99') or n != n.quantize(Decimal('.01')):
            raise ValueError('Enter a positive amount with at most two decimal places.')
        return n
    except (InvalidOperation, ValueError):
        raise ValueError('Enter a valid positive amount with at most two decimal places.')

def browse():
    q = request.args.get('q', '').strip()[:150]
    service = request.args.get('service', '').strip()[:100]
    rows = query_all('''SELECT * FROM vw_OpenProjects
        WHERE (Title LIKE ? OR ClientName LIKE ? OR ServiceName LIKE ?)
        AND (? = '' OR ServiceName = ?) ORDER BY PostedDate DESC, ProjectID DESC''',
        ('%'+q+'%', '%'+q+'%', '%'+q+'%', service, service))
    services = query_all('SELECT ServiceName FROM AIService ORDER BY ServiceName')
    return render_template('freelancer_browse_projects.html', rows=rows, services=services, q=q, service=service)

def details(project_id=None):
    if project_id is None:
        return redirect(url_for('freelancer_browse_projects'))
    fid = session.get('freelancer_id')
    if not fid:
        abort(403)
    project = query_one('''SELECT p.*, s.ServiceName FROM Project p JOIN AIService s ON s.ServiceID=p.ServiceID
        WHERE p.ProjectID=? AND (p.ProjectStatus='Open' OR EXISTS
        (SELECT 1 FROM Proposal WHERE ProjectID=p.ProjectID AND FreelancerID=?))''', (project_id, fid))
    if not project:
        abort(404)
    existing = query_one('SELECT ProposalID, ProposalStatus FROM Proposal WHERE ProjectID=? AND FreelancerID=?', (project_id, fid))
    if request.method == 'POST':
        try:
            if existing or project['ProjectStatus'] != 'Open':
                raise ValueError('This project is not available for a new proposal.')
            amount = positive_money(request.form.get('proposed_amount', ''))
            days = int(request.form.get('estimated_days', '0'))
            letter = request.form.get('cover_letter', '').strip()
            if not 1 <= days <= 2147483647 or len(letter) > 2000:
                raise ValueError('Enter valid estimated days and a cover letter of at most 2000 characters.')
            query_one('''SET NOCOUNT ON; DECLARE @id INT;
                EXEC dbo.sp_SubmitProposal @ProjectID=?, @FreelancerID=?,
                @ProposedAmount=?, @EstimatedDays=?, @CoverLetter=?, @NewProposalID=@id OUTPUT;
                SELECT @id AS ProposalID;''', (project_id, fid, amount, days, letter or None))
            flash('Proposal submitted.', 'success')
            return redirect(url_for('freelancer_my_proposals'))
        except (ValueError, DatabaseError) as e:
            flash(str(e), 'error')
        return redirect(url_for('freelancer_project_details', project_id=project_id))
    requirements = query_all('SELECT * FROM dbo.fn_GetProjectRequirements(?)', (project_id,))
    return render_template('freelancer_project_details.html', project=project, requirements=requirements, existing=existing)

def proposals():
    rows = query_all('''SELECT pr.*, p.Title FROM Proposal pr JOIN Project p ON p.ProjectID=pr.ProjectID
        WHERE pr.FreelancerID=? ORDER BY pr.SubmittedDate DESC, pr.ProposalID DESC''', (session.get('freelancer_id'),))
    return render_template('freelancer_my_proposals.html', rows=rows)

def withdraw(proposal_id):
    try:
        row = query_one('''SET NOCOUNT ON; UPDATE Proposal SET ProposalStatus='Withdrawn'
            OUTPUT inserted.ProposalID WHERE ProposalID=? AND FreelancerID=? AND ProposalStatus='Pending';''',
            (proposal_id, session.get('freelancer_id')))
        if not row:
            abort(404)
        flash('Proposal withdrawn.', 'success')
    except DatabaseError as e:
        flash(str(e), 'error')
    return redirect(url_for('freelancer_my_proposals'))

def post_project():
    cid = session.get('client_id')
    if not cid:
        abort(403)
    if request.method == 'POST':
        try:
            title = request.form.get('title', '').strip()
            description = request.form.get('description', '').strip()
            budget = positive_money(request.form.get('budget', ''))
            deadline = date.fromisoformat(request.form.get('deadline', ''))
            service = int(request.form.get('service_id', '0'))
            if not title or len(title)>150 or not description or len(description)>2000 or deadline<date.today():
                raise ValueError('Check title, description and deadline.')
            if not query_one('SELECT ServiceID FROM AIService WHERE ServiceID=?', (service,)):
                raise ValueError('Select a valid service.')
            skill_ids = request.form.getlist('skill_id')
            levels = request.form.getlist('level')
            notes = request.form.getlist('details')
            if not len(skill_ids)==len(levels)==len(notes) or len(skill_ids)>3:
                raise ValueError('Invalid requirement fields.')
            requirements = []
            for skill, level, note in zip(skill_ids, levels, notes):
                if not skill:
                    continue
                sid = int(skill)
                if level not in LEVELS or len(note)>300 or sid in [r[0] for r in requirements]:
                    raise ValueError('Check requirement level, details and duplicate skills.')
                if not query_one('SELECT SkillID FROM AISkill WHERE SkillID=?', (sid,)):
                    raise ValueError('Select a valid skill.')
                requirements.append((sid, level, note or None))
            sql = '''SET NOCOUNT ON; SET XACT_ABORT ON; BEGIN TRY BEGIN TRANSACTION;
                DECLARE @id INT; EXEC dbo.sp_PostProject @ClientID=?, @ServiceID=?, @Title=?,
                @Description=?, @Budget=?, @Deadline=?, @NewProjectID=@id OUTPUT;'''
            params = [cid, service, title, description, budget, deadline]
            for req in requirements:
                sql += ' EXEC dbo.sp_AddProjectRequirement @ProjectID=@id, @SkillID=?, @MinProficiency=?, @Details=?;'
                params.extend(req)
            sql += ' COMMIT TRANSACTION; SELECT @id AS ProjectID; END TRY BEGIN CATCH IF @@TRANCOUNT>0 ROLLBACK TRANSACTION; THROW; END CATCH;'
            row = query_one(sql, params)
            flash('Project posted: #'+str(row['ProjectID']), 'success')
            return redirect(url_for('client_post_project'))
        except (ValueError, DatabaseError) as e:
            flash(str(e), 'error')
    return render_template('client_post_project.html', services=query_all('SELECT * FROM AIService ORDER BY ServiceName'), skills=query_all('SELECT * FROM AISkill ORDER BY SkillName'), levels=LEVELS, today=date.today().isoformat())

def register(app):
    add_route(app, 'freelancer_browse_projects', '/freelancer/projects', browse, roles='Freelancer')
    add_route(app, 'freelancer_project_details', '/freelancer/projects', details, roles='Freelancer', idarg='project_id', methods=('GET','POST'))
    add_route(app, 'freelancer_my_proposals', '/freelancer/proposals', proposals, roles='Freelancer')
    add_route(app, 'freelancer_withdraw_proposal', '/freelancer/proposals/<int:proposal_id>/withdraw', withdraw, roles='Freelancer', methods=('POST',))
    add_route(app, 'client_post_project', '/client/projects/new', post_project, roles='Client', methods=('GET','POST'))
