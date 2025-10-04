# Business Requirements Document (BRD)  
**Project:** Recycle Rewards  
**Version:** 1.2  

---

## 1. Purpose
The Recycle Rewards project enables users to recycle materials and earn points redeemable for rewards. It connects recyclers, agents, and admins through a structured system that promotes recycling, transparency, and accountability.  

---

## 2. Objectives
- Incentivize recycling by rewarding participants.  
- Provide agents with a mobile app to verify and process submissions.  
- Equip admins with dashboards, analytics, and controls to manage the ecosystem.  
- Ensure auditability, scalability, and backward compatibility across all modules.  

---

## 3. Scope
- **In Scope:**  
  - Admin portal (user, agent, rewards, transactions, referrals, leaderboards).  
  - Recycler mobile app (OTP-based recycling, profile, dashboard, rewards, leaderboard).  
  - Agent mobile app (OTP validation, approvals, stats).  
  - Points, achievements, referrals, audit logging, reports, and Flutterwave/email integrations.  

- **Out of Scope:**  
  - Partnerships management automation (deprioritized).  
  - Any agent web portal.  
  - Termii SMS integration.  

---

## 4. Stakeholders
- **End Users (Recyclers):** Earn points for recycling.  
- **Collection Agents:** Verify submissions and allocate points using the agent mobile app.  
- **Admins:** Manage system, monitor activity, track transactions, and generate reports.  
- **Partners (NGOs/Companies):** Optional integration for waste tracking.  

---

## 5. User Stories
- As a **Recycler**, I want to submit recycling via OTP validation so I can earn points.  
- As a **Recycler**, I want to redeem rewards so I can benefit from participation.  
- As an **Agent**, I want to approve or reject submissions via OTP validation so I can ensure quality.  
- As an **Admin**, I want to track activity, manage rewards, and export reports so I can oversee the system.  

---

## 6. Functional Requirements

### Admin Portal
- Manage users, agents, admins, referrals, points, and leaderboards.  
- Track and export transactions (CSV/PDF).  
- Enforce RBAC roles and permissions.  
- Maintain audit logs for all sensitive actions.  

### Recycler Mobile App
- Sign up/login with phone, email, or Google.  
- OTP verification (email or push notification).  
- Perform recycling submissions:  
  - Drop-offs.  
  - Pick-ups.  
- View dashboard (points, achievements, history).  
- Redeem rewards (bank transfer, airtime, data, cable, electricity).  
- Referral system and leaderboard.  
- Profile management, FAQs, notifications, and biometrics login.  

### Agent Mobile App
- Secure login (with biometrics option).  
- OTP validation from recycler for each submission.  
- Process recycling submissions:  
  - Drop-offs.  
  - Pick-ups.  
- Approve/reject submissions with reason.  
- Allocate points instantly on approval.  
- View personal stats and transaction logs.  

---

## 7. Non-Functional Requirements
- **Performance:** Instant OTP validation and point allocation after approval.  
- **Security:** RBAC for admins, token abilities for agents/customers.  
- **Auditability:** Logs for approvals, rejections, role changes, stock updates.  
- **Scalability:** Support growing user base without breaking backward compatibility.  
- **Simplicity:** Always reuse existing structures, keep implementation minimal.  

---

## 8. Inputs and Outputs
- **Inputs:** User sign-up data, OTP codes, recycling submissions, reward claims, referrals.  
- **Outputs:** Points allocation, achievement unlocks, leaderboard rankings, rewards fulfillment, reports/exports.  

---

## 9. Assumptions
- Mobile app designs and email templates are ready.  
- Integration partners (Flutterwave for payouts, email provider for OTP/push) are available and stable.  
- Reward stock will be manually managed by admins.  

---

## 10. Edge Cases & Risks
- OTP delivery delays (email or push).  
- Duplicate submissions by users.  
- Agent error or fraud in approval.  
- Reward overselling if stock not updated quickly.  
- Integration downtime (Flutterwave).  
- Data consistency issues with leaderboards or totals.  

---

## 11. Acceptance Criteria
- User can recycle via OTP validation and see points instantly.  
- Rewards cannot be redeemed if stock = 0.  
- All admin and agent actions logged.  
- Reports exportable in CSV/PDF.  
- Mobile apps fully functional across all flows.  
- Simplicity and backward compatibility maintained.  
