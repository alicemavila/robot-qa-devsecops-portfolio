# Robot Framework QA & DevSecOps Portfolio

A production-grade test automation suite built with **Robot Framework (Python 3.12+)** targeting the public **Practice Software Testing** platform:
- **Frontend UI**: https://practicesoftwaretesting.com
- **Backend API**: https://api.practicesoftwaretesting.com
- **API Docs**: https://api.practicesoftwaretesting.com/api/documentation

---

## Architecture & Test Pyramid

```text
                       /\
                      /  \        E2E UI (tests/e2e/)
                     /    \       Playwright (Browser) + API Seeding
                    /------\
                   /        \     Service Integration (tests/integration/)
                  /          \    Chained API workflows (User -> Auth -> Cart -> Invoice)
                 /------------\
                /              \  API & Contract (tests/api/)
               /________________\ Functional, Negative, OWASP BOLA/IDOR & JSON Schema
```

### Engineering & Design Patterns
- **Page Object Model (POM)** in `resources/ui/pages/` and `resources/ui/components/` — all locators and UI interactions are encapsulated away from test cases, relying strictly on Playwright auto-waiting and explicit element states (zero fixed `Sleep`).
- **Service Object Pattern** in `resources/api/` — HTTP requests, Bearer token handling, and JSON Schema contract validation are isolated in reusable service resources.
- **API Seeding** — E2E tests register and authenticate fresh users via API before opening the browser, eliminating flakiness and dependency on shared database state.
- **Dynamic Test Data** — Python `Faker` generates isolated user credentials and addresses per test execution.
- **Log Sanitization** — Sensitive authentication calls wrap payloads and `Authorization` headers in `TRY ... FINALLY` blocks with `Set Log Level NONE` to prevent credential leakage in CI artifacts.

---

## Project Structure

```text
robot-qa-devsecops-portfolio/
├── .github/workflows/
│   └── qa-devsecops-pipeline.yml    # 3-Stage CI/CD & DevSecOps pipeline
├── config/
│   └── environments.yaml            # Base URLs, timeouts, browser flags
├── resources/
│   ├── common/
│   │   ├── hooks.resource           # API/Suite setup & teardown
│   │   ├── ui_hooks.resource        # Browser lifecycle & PASS/FAIL screenshot capture
│   │   └── faker_data.resource      # Dynamic Faker data generators
│   ├── api/
│   │   ├── auth_service.resource    # Auth & user service keywords
│   │   ├── product_service.resource # Product catalog service keywords
│   │   ├── cart_service.resource    # Cart & invoice service keywords
│   │   └── schemas/                 # JSON Schema contracts
│   └── ui/
│       ├── components/              # Shared UI components (navbar)
│       └── pages/                   # Page Objects (login, catalog, checkout)
├── tests/
│   ├── api/                         # API functional, negative, BOLA/IDOR & contract tests (10 tests)
│   ├── integration/                 # Chained API service & cart persistence tests (2 tests)
│   └── e2e/                         # End-to-End UI tests with API seeding & route guards (4 tests)
├── .env.example                     # Environment variables template
├── .gitignore                       # Ignores .env, .venv/, results/, caches
├── pyproject.toml                   # Robocop 9.5+, Robotidy & Bandit configuration
└── requirements.txt                 # Python dependencies
```

---

## Local Setup

### Prerequisites
- **Python 3.12+**
- **Node.js (LTS / 20+)** — required by `robotframework-browser` to run Playwright's Node backend.

### Installation
Create and activate a virtual environment:

```bash
python -m venv .venv
# Windows (PowerShell)
.\.venv\Scripts\Activate.ps1
# Linux/macOS
source .venv/bin/activate
```

Install dependencies and initialize Playwright Chromium:

```bash
pip install -r requirements.txt
rfbrowser init chromium
```

Configure environment variables (optional):

```bash
cp .env.example .env
```

---

## Running Tests & Quality Gates

Run Robot Framework linter:

```bash
robocop check resources/ tests/
```

Run all test suites (16 tests):

```bash
robot --outputdir results tests/
```

Run API & Contract tests (10 tests):

```bash
robot --outputdir results/api -i api tests/
```

Run Integration tests (2 tests):

```bash
robot --outputdir results/integration -i integration tests/
```

Run E2E UI tests (4 tests, headless by default):

```bash
robot --outputdir results/e2e -i e2e tests/
```

Run E2E UI tests in headed mode:

```bash
robot --outputdir results/e2e -v HEADLESS:False -i e2e tests/
```

---

## DevSecOps & Quality Gates

The GitHub Actions pipeline (`.github/workflows/qa-devsecops-pipeline.yml`) enforces Shift-Left Security and Quality Gates before any test execution:

- **Secret Scanning (`gitleaks`)**: Prevents accidental commits of tokens, passwords, or API keys.
- **Robot Framework Linter (`robocop`)**: Enforces strict coding standards, modern Robot 7 syntax, and structural rules via `pyproject.toml`.
- **Python SAST (`bandit`)**: Scans Python helpers and configurations for security anti-patterns.
- **Dependency SCA (`pip-audit`)**: Audits `requirements.txt` against known CVEs.
- **Fail-Fast Execution**: Runs fast `api` and `integration` layers before `e2e` browser tests.
- **Audit Artifacts**: Always uploads `log.html`, `report.html`, `output.xml`, and E2E screenshots (`results/e2e/browser/screenshot/`).
