 CurlCred Smart Contract

CurlCred is a Claritybased smart contract for a microlending platform that empowers established stylists to provide small loans to new stylists for equipment and training purposes. The contract manages the entire loan lifecycle from creation through repayment and completion.

 Overview

CurlCred enables financial inclusion within the beauty industry by creating a peertopeer lending mechanism. Established stylists can offer loans to emerging professionals, fostering community growth and skill development while earning interest on their capital.

 Features

 Stylist Verification: Contract owner maintains a registry of established stylists who are eligible to offer loans
 Loan Creation: Established stylists can create loan offers specifying amount, interest rate, and term length
 Loan Management: Borrowers can accept or reject loan offers with full transparency
 Repayment Tracking: Automated tracking of loan repayments with validation to prevent overpayment
 Loan Completion: Lenders can mark loans as completed once repayment terms are satisfied
 Interest Calculation: Builtin function to calculate total amount owed including interest

 Contract Functions

 Public Functions

 addestablishedstylist(stylist: principal)  Register a new established stylist (owner only)
 removeestablishedstylist(stylist: principal)  Unregister an established stylist (owner only)
 createloanoffer(borrower: principal, amount: uint, interestrate: uint, termmonths: uint)  Create a new loan offer
 acceptloanoffer(loanid: uint)  Accept a pending loan offer
 rejectloanoffer(loanid: uint)  Reject a pending loan offer
 repayloan(loanid: uint, amount: uint)  Record a loan repayment
 completeloan(loanid: uint)  Mark a loan as completed (lender only)

 ReadOnly Functions

 getloan(loanid: uint)  Retrieve loan details
 getrepayment(loanid: uint)  Retrieve repayment history
 isestablishedstylist(stylist: principal)  Check if a stylist is established
 getnextloanid()  Get the next available loan ID
 calculatetotalowed(loanid: uint)  Calculate total amount owed including interest

 Loan Lifecycle

1. Pending: Lender creates a loan offer; borrower has not yet responded
2. Accepted: Borrower accepts the loan offer; repayments can now be made
3. Rejected: Borrower rejects the loan offer; loan is inactive
4. Completed: Lender marks the loan as completed after repayment terms are satisfied

 Data Structures

 Loan Offer
 lender: Principal address of the established stylist offering the loan
 borrower: Principal address of the new stylist receiving the loan
 amount: Loan amount in microSTX
 interestrate: Interest rate as a percentage (e.g., 5 for 5%)
 termmonths: Loan term in months
 status: Current loan status (pending, accepted, rejected, completed)
 createdat: Block height when loan was created
 acceptedat: Block height when loan was accepted (optional)

 Loan Repayment
 totalrepaid: Total amount repaid so far
 lastpaymentat: Block height of the last payment

 Error Codes

 u1: Unauthorized  caller is not authorized for this action
 u2: Loan not found  specified loan ID does not exist
 u3: Invalid amount  amount or term is zero or invalid
 u4: Not established  caller is not an established stylist
 u5: Loan not pending  loan is not in pending status
 u6: Unauthorized borrower  caller is not the loan borrower
 u7: Loan not accepted  loan has not been accepted yet
 u8: Repayment exceeds balance  repayment amount exceeds remaining loan balance

 Testing

Run clarinet check to validate the contract for syntax and type errors:

bash
clarinet check


Run tests with:

bash
clarinet test


 Deployment

Deploy to the Stacks blockchain using:

bash
clarinet deploy


 License

This project is licensed under the MIT License
