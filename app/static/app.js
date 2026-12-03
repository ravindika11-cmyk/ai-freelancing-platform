function openModal(id) {
  const el = document.getElementById(id);
  if (el) el.classList.add('open');
}

function closeModal(id) {
  const el = document.getElementById(id);
  if (el) el.classList.remove('open');
}

function confirmAction(title, message, onConfirmCallback) {
  let modal = document.getElementById('globalConfirmModal');
  if (!modal) {
    modal = document.createElement('div');
    modal.id = 'globalConfirmModal';
    modal.className = 'modal-backdrop';
    modal.innerHTML = `
      <div class="modal-box">
        <div class="modal-title" id="confirmModalTitle">Confirm Action</div>
        <div class="modal-body" id="confirmModalBody">Are you sure you want to proceed?</div>
        <div class="modal-footer">
          <button type="button" class="btn btn-secondary" onclick="closeModal('globalConfirmModal')">Cancel</button>
          <button type="button" class="btn btn-danger" id="confirmModalYesBtn">Confirm</button>
        </div>
      </div>
    `;
    document.body.appendChild(modal);
  }
  document.getElementById('confirmModalTitle').textContent = title;
  document.getElementById('confirmModalBody').textContent = message;
  const yesBtn = document.getElementById('confirmModalYesBtn');
  yesBtn.onclick = function() {
    closeModal('globalConfirmModal');
    if (typeof onConfirmCallback === 'function') onConfirmCallback();
  };
  openModal('globalConfirmModal');
}

function showBanner(type, text) {
  const container = document.getElementById('flash-container');
  if (!container) return;
  const div = document.createElement('div');
  div.className = 'alert ' + (type === 'error' ? 'alert-error' : 'alert-success');
  div.innerHTML = `<span>${text}</span><button type="button" style="background:none;border:none;cursor:pointer;font-weight:bold;" onclick="this.parentElement.remove()">×</button>`;
  container.prepend(div);
}

function filterTable(inputId, tableId) {
  const query = document.getElementById(inputId).value.toLowerCase();
  const rows = document.querySelectorAll(`#${tableId} tbody tr`);
  let visible = 0;
  rows.forEach(row => {
    if (row.classList.contains('empty-row')) return;
    const match = row.textContent.toLowerCase().includes(query);
    row.style.display = match ? '' : 'none';
    if (match) visible++;
  });
}

/* Ask for confirmation, then send a POST request (used for suspend, cancel, accept, resolve ...). */
function confirmPost(title, message, url, fields) {
  confirmAction(title, message, function () {
    const f = document.createElement('form');
    f.method = 'post';
    f.action = url;
    Object.entries(fields || {}).forEach(function (kv) {
      const i = document.createElement('input');
      i.type = 'hidden';
      i.name = kv[0];
      i.value = kv[1];
      f.appendChild(i);
    });
    document.body.appendChild(f);
    f.submit();
  });
}
