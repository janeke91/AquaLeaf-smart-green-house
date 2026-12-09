# Week 4 - test checklist

| # | Steps | Expected | Pass |
|---|-------|----------|------|
| T1 | Log in as zhansaya with the correct password | Home opens | Passed |
| T2 | Log in with a wrong password | Red error "Неверный логин или пароль" | Passed |
| T3 | Sign out (profile -> Выйти) | Login screen | Passed |
| T4 | Log in as aigerim | Different greenhouse and values (19 C, 55 %) | Passed |
| T5 | Change airTemp in Firebase console | Home updates without restart, time of update changes | Passed |
| T6 | Toggle irrigation, ventilation, heating | Confirmation message, isOn changes in devices within 5 s | Passed |
| T7 | Run node simulate.js --demo | Home values change by themselves | Passed |
