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
               /________________\ Functional, Negative, Security & JSON Schema
```

### Design Patterns
- **Page Object Model (POM)** in `resources/ui/pages/` and `resources/ui/components/` — all locators and UI interactions are encapsulated away from test cases.
- **Service Object Pattern** in `resources/api/` — HTTP requests, Bearer token handling, and JSON Schema contract validation are isolated in reusable service resources.
- **API Seeding** — E2E tests register and authenticate fresh users via API before opening the browser, eliminating dependency on pre-existing database state.
- **Dynamic Test Data** — `FakerLibrary` generates isolated user credentials and addresses per test execution.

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
│   │   ├── hooks.resource           # Suite/Test Setup & Teardown, failure screenshots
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
│   ├── api/                         # API functional, negative, security & contract tests
│   ├── integration/                 # Chained API service integration tests
│   └── e2e/                         # End-to-End UI tests with API seeding
├── .env.example                     # Environment variables template
├── .robocop                         # Strict Robot Framework lint rules
├── pyproject.toml                   # Bandit & Robotidy configuration
└── requirements.txt                 # Pinned Python dependencies
```

---

## Local Setup

1. **Create and activate a virtual environment (Python 3.12+):**
   ```bash
   python -m venv .venv
   # Windows (PowerShell)
   .\.venv\Scripts\Activate.ps1
   # Linux/macOS
   source .venv/bin/activate
   ```

2. **Install dependencies and initialize Playwright:**
   ```bash
   pip install -r requirements.txt
   rfbrowser init chromium
   ```

3. **Configure environment variables (optional):**
   ```bash
   cp .env.example .env
   ```

---

## Running Tests

- **Run all tests:**
  ```bash
  robot --outputdir results tests/
  ```
- **Run API & Contract tests:**
  ```bash
  robot --outputdir results -i api tests/
  ```
- **Run Integration tests:**
  ```bash
  robot --outputdir results -i integration tests/
  ```
- **Run E2E UI tests (headless by default):**
  ```bash
  robot --outputdir results -i e2e tests/
  ```
- **Run E2E UI tests in headed mode:**
  ```bash
  robot --outputdir results -v HEADLESS:False -i e2e tests/
  ```
- **Run Smoke suite:**
  ```bash
  robot --outputdir results -i smoke tests/
  ```

---

## DevSecOps & Quality Gates

The GitHub Actions pipeline (`.github/workflows/qa-devsecops-pipeline.yml`) enforces Shift-Left Security and Quality Gates before any test execution:

1. **Secret Scanning (`gitleaks`)**: Prevents accidental commits of tokens, passwords, or API keys.
2. **Robot Framework Linter (`robocop`)**: Enforces strict coding standards, keyword length, and structure.
3. **Python SAST (`bandit`)**: Scans Python configurations and helpers for security anti-patterns.
4. **Dependency SCA (`pip-audit`)**: Audits `requirements.txt` against known CVEs.
5. **Fail-Fast Execution**: Runs fast `api` and `integration` layers before `e2e` browser tests.
6. **Audit Artifacts**: Always uploads `log.html`, `report.html`, `output.xml`, and failure screenshots.
