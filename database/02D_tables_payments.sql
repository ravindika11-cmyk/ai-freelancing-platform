-- 02D: Tables for Module D (Assignments and payments)
USE AIFreelanceDB;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE Assignment (
    AssignmentID     INT IDENTITY(1,1) NOT NULL,
    StartDate        DATE              NOT NULL,
    EndDate          DATE              NULL,
    AgreedAmount     DECIMAL(10,2)     NOT NULL,
    AssignmentStatus VARCHAR(15)       NOT NULL CONSTRAINT DF_Assignment_Status DEFAULT 'Active',
    ProposalID       INT               NOT NULL,
    CONSTRAINT PK_Assignment PRIMARY KEY (AssignmentID),
    CONSTRAINT UQ_Assignment_Proposal UNIQUE (ProposalID),
    CONSTRAINT CK_Assignment_Amount CHECK (AgreedAmount > 0),
    CONSTRAINT CK_Assignment_Dates CHECK (EndDate IS NULL OR EndDate >= StartDate),
    CONSTRAINT CK_Assignment_Status CHECK (AssignmentStatus IN ('Active', 'Completed', 'Cancelled')),
    CONSTRAINT FK_Assignment_Proposal FOREIGN KEY (ProposalID)
        REFERENCES Proposal (ProposalID) ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

CREATE TABLE Payment (
    PaymentID      INT IDENTITY(1,1) NOT NULL,
    Amount         DECIMAL(10,2)     NOT NULL,
    PaymentDate    DATE              NOT NULL CONSTRAINT DF_Payment_Date DEFAULT GETDATE(),
    PaymentMethod  VARCHAR(20)       NOT NULL,
    PaymentStatus  VARCHAR(15)       NOT NULL CONSTRAINT DF_Payment_Status DEFAULT 'Pending',
    TransactionRef VARCHAR(50)       NULL,
    AssignmentID   INT               NOT NULL,
    CONSTRAINT PK_Payment PRIMARY KEY (PaymentID),
    CONSTRAINT CK_Payment_Amount CHECK (Amount > 0),
    CONSTRAINT CK_Payment_Method CHECK (PaymentMethod IN ('Credit Card', 'Bank Transfer', 'Online Wallet')),
    CONSTRAINT CK_Payment_Status CHECK (PaymentStatus IN ('Pending', 'Paid', 'Failed', 'Refunded')),
    CONSTRAINT FK_Payment_Assignment FOREIGN KEY (AssignmentID)
        REFERENCES Assignment (AssignmentID) ON DELETE NO ACTION ON UPDATE NO ACTION
);
GO

-- TransactionRef must be unique, but only when it has a value.
CREATE UNIQUE INDEX UX_Payment_TransactionRef
    ON Payment (TransactionRef)
    WHERE TransactionRef IS NOT NULL;
GO