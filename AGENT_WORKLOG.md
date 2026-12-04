# HW4 Agent Worklog

Claude Code was the only AI tool.

| Date       | Tool/task                                                                                   | Student review                                                                                                                                                                                                      | Evidence                                                   |
| ---------- | ------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------- |
| 2026-12-04 | Claude Code (Opus 5.5): fork, design spec, implementation plan.                             | I asked the agent to write a spec first, like in homeworks before. I chose UIKit and MVVM because I used UIKit in HW3 and it is easier to test. Then I read the spec and the plan in Plannotator and approved them. | Spec and plan approved in Plannotator; not committed.      |
| 2026-12-04 | Claude Code (Opus 5.5 subagent): spec check and a small prototype UI test.                  | The reviewer found 3 riskes in the spec. I decided to check all 3 with a prototype, because the grading is like all-or-nothing. A disabled button is still "hittable", so we hide the buttons too.                  | Prototype results in the spec; prototype code deleted.     |
| 2026-12-04 | Claude Code (Sonnet 5.5 subagents): launch config, `FavoritesStore`, `DiscoveryViewModel`.  | I chose the mode where one agent writes code and another agent reviews every task. The first agent made up wrong identifiers (`favorites.row.<id>` instead of `favorite.<id>`), and the main agent caught it, so we fixed them to match the task.                                      | `01314db`, `bd44671`, `2e55556`, `2df89df`; 16 unit tests. |
| 2026-12-04 | Claude Code (Opus 5.5 subagents): discovery screen, tab bar, favorites screen, persistence. | I ran the app in Xcode and it worked: I saw a cat, the next button and the favorites tab.                                                                                                                           | `45eaa8a`, `261363e`; 8 UI tests.                          |
| 2026-12-04 | Claude Code (Opus 5.5): final review and fixes.                                             | I agree with the main finding. Our test helpers can have the same names as the teacher's tests, and then the project will not build.                                                                                | `3d59b64`; re-review clean.                                |
| 2026-12-04 | Claude Code (Opus 5.5): drafts of `PLAN.md`, this worklog and the PR text.                  | I also asked the agent to stop before the PR seperately, because I wanted to check these files myself.                                                                                                              | This file.                                                 |

## Final review

- Disclosure: Claude Code only. Opus 5.5 ran the session, the spec, the plan and the final review. Subagents used Sonnet 5.5 (tasks 1–3) and Opus 5.5 (tasks 4–5).
- Rejected or revised:
  - Rejected: identifiers the agent invented (`favorites.row.<id>`); we use the ones from the task.
  - Revised: "disable buttons while loading" became "hide and disable", after the prototype.
  - Rejected: `assertionFailure` when saving favorites fails, because it can crash test builds.
  - I did not let the agent push or open the PR alone. I wanted to read the docs and the PR text first.
- Local tests: 2026-12-04, Xcode 27.2, iPhone 17, commit `3d59b64`, README command → `** TEST SUCCEEDED **`, 17 unit and 9 UI tests, 0 failures.
- CI: did not start. GitHub could not give a `macos-15` runner: every job was cancelled after 15 minutes in the queue with 0 steps ("The job was not acquired by Runner of type hosted even after multiple attempts", "Due to capacity constraints, jobs targeting macOS arm64 runners may experience longer queue times"). I re-ran it several times with the same result. PR run: https://github.com/Daria-Korotych/apd-hw-4/actions/runs/47391688017, push run: https://github.com/Daria-Korotych/apd-hw-4/actions/runs/47391687199. The local run above is the test evidence.
- Risks: my Xcode is 27.2, the grader uses 26.3, so CI is the real check. The bonus is not done.
