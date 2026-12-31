<div align="center">

# 🩺 Metraisin AI

### From scattered medical records to traceable answers<img width="2816" height="1536" alt="development-progress" src="https://github.com/user-attachments/assets/279c7cd7-a35f-48d8-8bf9-3c008763c523" />
<img width="2816" height="1536" alt="development-history" src="https://github.com/user-attachments/assets/8c82b7c9-c39a-4026-9366-10994900c15c" />



**Medical document intelligence, built in this codebase as *MedTrace AI*.**<br>
Upload clinical documents, extract their text, redact identifiers and ask questions with page citations.

![Python](https://img.shields.io/badge/Python-3.12%2B-2563EB)
![FastAPI](https://img.shields.io/badge/Backend-FastAPI-2563EB)
![Flutter](https://img.shields.io/badge/Frontend-Flutter%20Web-2563EB)
![PostgreSQL](https://img.shields.io/badge/Database-PostgreSQL%2016-2563EB)
![Status](https://img.shields.io/badge/Status-Research%20prototype-F59E0B)
![License](https://img.shields.io/badge/License-MIT-2563EB)

</div>

> [!WARNING]
> Research prototype. Not a medical device and not verified as compliant with any health-data regulation. Use synthetic data only and read the [known issues](docs/LIMITATIONS.md).

## Contents

[Overview](#overview) · [Features](#key-features) · [Development history](#ai-development-history-and-architecture) · [Process](#meaningful-development-process) · [Architecture](#system-architecture) · [Modules](#core-software-modules) · [Stack](#technology-stack) · [Workflow](#application-workflow) · [Setup](#installation-and-setup) · [Screenshots](#screenshots-and-demonstration) · [Use cases](#applications-and-use-cases) · [Advantages](#project-advantages) · [Limitations](#limitations-and-future-scope) · [Structure](#repository-structure) · [Security](#privacy-and-security) · [Credits](#contributors-and-acknowledgements) · [License](#license-and-references)

## Overview

A patient's history is often spread across lab reports, prescriptions, clinical notes, imaging reports and discharge summaries. Reconstructing it by hand is slow, and checking where each fact came from is harder still.

Metraisin AI brings those files into one workspace. OCR reads scanned pages, a language model answers from the retrieved text, and citations point back to the source page. The larger goal is a **chronological, source-traceable patient timeline**, which is not yet built.

## Key features

| Feature | What it does | Status |
|---|---|---|
| 📄 Multi-format parsing | PDF, DOC, DOCX, TXT, CSV, XLS, XLSX, PPT, PPTX, PNG, JPG, JPEG | ✅ Backend |
| 🔍 OCR | Reads images and low-text PDF pages | ✅ Backend |
| 🔐 Accounts | Email and password with JWT access and refresh tokens | ✅ Implemented |
| 🛡️ Redaction | Detects identifiers, including Aadhaar, ABHA and MRN patterns | ⚠️ Search index keeps raw text |
| 💬 Cited Q&A | Streams answers with document and page references | ✅ Backend |
| 🌐 Web upload and document list | Flutter screens for managing files | ⚠️ Do not match the API yet |
| 🧬 Clinical extraction | Diagnoses, medications, labs, procedures | 🔜 Planned |
| 🗓️ Patient timeline | Linked events in date order | 🔜 Planned |

## AI development history and architecture
<img src="PASTE_HISTORY_URL_HERE" alt="Seven development phases from problem definition to testing" width="100%">
<p align="center">
  <img src="assets/images/development-history.png" alt="Seven development phases from problem definition to testing" width="100%">
  <br><em>Figure 1. Development plan across seven phases.</em>
</p>

The plan moves from the problem (fragmented records) through system design, the Flutter interface, the FastAPI backend, security, integration and testing. In the current code, the parsing, OCR, redaction and question-answering foundations exist. Entity extraction, relationship detection and timeline services in the figure are **still planned**.

The AI layer combines ready-made components: Tesseract for OCR, spaCy with Microsoft Presidio for identifier detection, and Gemini, OpenAI or Anthropic for answers. This project trains no model of its own. More in [AI development](docs/AI_DEVELOPMENT.md).

## Meaningful development process
<img src="PASTE_PROGRESS_URL_HERE" alt="Project areas and demonstration flow from sign-in to AI copilot" width="100%">
<p align="center">
  <img src="assets/images/development-progress.png" alt="Project areas and demonstration flow from sign-in to AI copilot" width="100%">
  <br><em>Figure 2. Project areas and the intended demonstration flow.</em>
</p>

Work is organised in layers, so each can be built and tested on its own: interface, authentication, ingestion, processing, then features and assurance. This figure shows the **intended** product. Google Sign-In, clinical extraction, the timeline and specialty filtering are not in the current code. See [methodology](docs/METHODOLOGY.md).

## System architecture

```mermaid
flowchart TD
  U([User]) --> W["Flutter Web client"]
  W -->|REST and SSE| N["Nginx"]
  N --> API["FastAPI backend"]
  API --> PG[("PostgreSQL")]
  API --> S3[("MinIO or S3")]
  API --> RD[("Redis queue")]
  RD --> WK["arq worker"]
  WK --> S3
  WK --> AI["Parsers, OCR, redaction"]
  AI --> PG
  API --> LLM["LLM provider"]
```

| Layer | Role |
|---|---|
| Frontend | Sign-in, workspace, documents and chat screens (Riverpod state) |
| Backend | Authentication, uploads, chat, rate limits and audit events |
| AI processing | Worker parses and redacts; the API retrieves context and calls the LLM |
| Document intelligence | Text, page and table extraction, split into searchable chunks |
| Patient timeline | Planned; no service or database tables yet |

**Data flow:** a file is validated and stored, a job is queued, the worker parses it and writes results to PostgreSQL. A question triggers keyword retrieval, and the best chunks go to the LLM. The [target design](assets/images/target-architecture.jpg) shows where the architecture is heading.

## Core software modules

| Module | Purpose | Role in the system |
|---|---|---|
| [API routes](backend/app/api/v1) | Auth, documents, chat, formats, health | Entry point for the client |
| [Parsers](backend/app/services/parsers) | One parser per file family | Turns files into text and pages |
| [Redaction](backend/app/services/redaction.py) | Finds and masks identifiers | Privacy layer |
| [Retrieval](backend/app/services/retrieval.py) | Chunks and ranks text by keywords | Supplies grounded context |
| [LLM providers](backend/app/services/llm) | Common interface to three vendors | Generates answers |
| [Storage](backend/app/services/storage.py) | S3 with local fallback | Keeps original files |
| [Worker](backend/app/workers) | Background jobs | Keeps uploads responsive |
| [Web client](frontend/lib) | Screens, providers, repositories | User experience |

## Technology stack

| Technology | Purpose | Implementation role |
|---|---|---|
| Flutter, Dart, Riverpod | Web interface | Screens and state |
| FastAPI, Pydantic | API | Routes and validation |
| SQLAlchemy, Alembic | Data access | Models and migrations |
| PostgreSQL 16 | Database | Users, documents, chunks, chat |
| Redis, arq | Queue | Background parsing and rate limits |
| MinIO / S3 | Object storage | Uploaded files |
| PyMuPDF, pdfplumber, python-docx, python-pptx, pandas, openpyxl | Parsing | Text and table extraction |
| Tesseract | OCR | Scanned content |
| Presidio, spaCy | NLP | Identifier redaction |
| Docker Compose, Nginx, GitHub Actions | Delivery | Containers, proxy, CI |

## Application workflow

1. **Register or sign in** with email and password.
2. **Upload** a document (use the API for now, see the note below).
3. **Process:** the worker extracts text and runs redaction.
4. **Ask** a question in a chat session.
5. **Verify** the answer against the cited pages.

```mermaid
flowchart LR
  A[Sign in] --> B[Upload] --> C[Validate and store] --> D[Parse and OCR] --> E[Redact and index]
  E --> F[Ask a question] --> G[Retrieve chunks] --> H[LLM answer with citations] --> I[Verify source]
```

> [!NOTE]
> The web upload button calls a route the backend does not provide. Use `POST /api/v1/documents` from the API docs page until this is fixed.

## Installation and setup

**Prerequisites:** Git, Docker with Compose, and an API key for Gemini, OpenAI or Anthropic. The default Gemini model in the code is retired, so update `backend/app/services/llm/gemini.py` or choose another provider.

```bash
git clone https://github.com/<your-username>/Metraisin-AI.git
cd Metraisin-AI
cp .env.example .env        # set LLM_PROVIDER and its API key
docker compose up --build -d
docker compose exec api alembic upgrade head   # creates the tables
```

Open the web app at `http://localhost:8080` and the API docs at `http://localhost:8000/docs`. These Docker steps have not yet been run end to end.

<details>
<summary><b>Run without containers for the app</b></summary>

Also requires Python 3.12+, Flutter, Tesseract and LibreOffice.

```bash
make dev                      # PostgreSQL, Redis, MinIO
docker compose up createbuckets
cp .env.example backend/.env
cd backend
python -m venv .venv && source .venv/bin/activate   # Windows: .venv\Scripts\activate
pip install -e ".[dev]"
python -m spacy download en_core_web_sm
alembic upgrade head
uvicorn app.main:app --reload --port 8000
```

In a second terminal, from `backend/` with the environment active:

```bash
arq app.workers.tasks.WorkerSettings
```

In a third, from the repository root:

```bash
cd frontend
flutter pub get
flutter run -d chrome --web-port 8080 --dart-define=API_BASE_URL=http://localhost:8000
```

</details>

Production notes are in [installation](docs/INSTALLATION.md).

## Screenshots and demonstration

Application screenshots have not been added yet. The figures above are project graphics, not captures of the running software.

**Verified on 31 December 2026:** 32 of 33 backend tests passed; the failing test found false-positive redactions. The server health check responded. Flutter, Docker and live LLM calls were not tested ([results](docs/RESULTS.md)).

## Applications and use cases

| Today, with synthetic data | Potential, after further work and validation |
|---|---|
| Searching and questioning document sets | Patient history review before consultations |
| Experimenting with de-identification | Discharge and referral preparation |
| Teaching document-AI pipelines | Research cohort organisation |

## Project advantages

- One pipeline for many file types.
- Answers carry page references, so they can be checked.
- The LLM vendor can be switched through configuration.
- Background processing separates heavy parsing from the API.
- Modular layout makes extraction and timeline services straightforward to add.

## Limitations and future scope

| Current limitation | Next step |
|---|---|
| Unredacted page text is indexed and sent to the LLM | Index redacted text only |
| Web upload and list do not match the API | Align routes and response fields |
| Without a Gemini key, a fixed placeholder answer can appear | Return a clear error |
| `DEMO_MODE` does not block real data | Enforce it at upload |
| Keyword-only retrieval | Add vector search |
| No clinical extraction or timeline | Build and evaluate both |

Full list: [limitations](docs/LIMITATIONS.md) and [roadmap](docs/FUTURE_SCOPE.md).

## Repository structure

```text
Metraisin-AI/
├── .github/workflows/     CI pipeline
├── architecture/          Diagrams
├── assets/images/         Project graphics
├── backend/
│   ├── alembic/           Migrations
│   ├── app/               API, services, workers, database
│   ├── scripts/
│   └── tests/
├── docs/                  Documentation and references
├── frontend/
│   ├── assets/  lib/  test/  web/
├── .env.example
├── docker-compose.yml
├── docker-compose.prod.yml
├── Makefile
├── requirements.txt
├── CONTRIBUTING.md
├── LICENSE
└── README.md
```

## Privacy and security

- Never upload real patient records to this prototype.
- Keep API keys in `.env`, which Git ignores. Do not commit it.
- Replace every default password and `JWT_SECRET` before deployment.
- Text sent to a hosted LLM leaves your system.
- The [HIPAA document](docs/HIPAA.md) is a design specification, not a certification.

## Contributors and acknowledgements

**Rithish**, project owner. Contributions are welcome: see [CONTRIBUTING](CONTRIBUTING.md). Thanks to the maintainers of FastAPI, Flutter, Presidio, spaCy and Tesseract.

## License and references

Released under the [MIT License](LICENSE). Bundled Libre Franklin fonts use the SIL Open Font License.

- [Project presentation (PDF)](docs/references/medtrace-presentation.pdf) and [all references](docs/REFERENCES.md)
- [FastAPI](https://fastapi.tiangolo.com) · [Flutter](https://docs.flutter.dev) · [Presidio](https://microsoft.github.io/presidio/) · [Tesseract](https://github.com/tesseract-ocr/tesseract)
