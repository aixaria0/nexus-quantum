# Nexus Quantum

[![License: Apache 2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)
[![QLF Formal Verification](https://github.com/aixaria0/nexus-quantum/actions/workflows/deploy.yml/badge.svg)](https://github.com/aixaria0/nexus-quantum/actions/workflows/deploy.yml)

An experimental quantum-computation research workbench exploring how explicit mathematical conditions and bounded parameter policies can inform optimization workflows. The repository retains a Lean 4 null-cone artifact, a Python/FastAPI prototype, and a browser visualization.

## Explore the project

- [Public browser preview](https://aixaria0.github.io/nexus-quantum/) — illustrative, client-side dashboard, not a live experiment or hardware telemetry.
- [Formal artifact](backend/qlf_math/QLF_NullCone.lean) — theorem source and exact hypotheses.
- [Formal verification runs](https://github.com/aixaria0/nexus-quantum/actions/workflows/deploy.yml) — authoritative status for each checked revision.

## Evidence boundary

The Lean artifact states that a nonempty, pure-phase QLF string satisfying `achieves_ZFA` has a spectral mode equal to a nonzero complex scalar times the identity matrix. It is a statement about that mathematical representation, not a proof of physical quantum optimization, a universal energy bound, or a numerical optimization policy.

The last recorded formal verification at revision [`d1cbd36`](https://github.com/aixaria0/nexus-quantum/commit/d1cbd3623f3877c4f2f70b272ff107b81dc30be9) [failed at the Null Cone check](https://github.com/aixaria0/nexus-quantum/actions/runs/34379861313/job/102561754859). An earlier green Pages deployment is not evidence that Lean passed. Inspect the check results for the exact revision under review. Until a passing check is available, the theorem is a candidate formal artifact, not a verified result.

| Component | Present scope |
|---|---|
| Lean 4 null-cone artifact | Mathematical definitions and a theorem over QLF phase strings; the exact revision must be machine-checked. |
| Python constraint policy | Runtime numeric checks; bounds are application choices, not a refinement proof of the Lean theorem. |
| Circuit prototype | Qiskit Aer sampling; the energy score and spectral scalar are heuristics/proxies, not Hamiltonian expectations or proof certificates. |
| Mitigation prototype | Illustrative fold-factor/mitigation metrics, not measured hardware ZNE. |
| Public browser preview | Scripted messages and a synthetic trace; no backend connection, live prover, simulator execution, hardware or measured error reduction. |

In particular, this repository does **not** establish that the Lean theorem enforces the Python numeric bounds, that a valid policy sample proves convergence, or that hardware errors have been reduced.

## Run the offline preview-behavior check

Open `index.html` to see the documented browser presentation. The page uses CDN-hosted presentation dependencies, so a connection (or locally cached dependencies) is needed for rendering. The preview behavior can be checked without network access or credentials:

```bash
node tests/static-preview.test.cjs
```

## Experimental backend

The prototype uses the separately listed backend dependencies:

```bash
cd backend
python3.11 -m venv .venv
. .venv/bin/activate
pip install -r requirements_agent_vqe.txt
unset GEMINI_API_KEY
python main_agent_vqe.py
```

This is the intended experimental entry point, not a claim that the pinned historical dependencies have been installed and exercised on every platform. The historical pins were reconciled with the published [Qiskit 0.43.0 distribution](https://pypi.org/project/qiskit/0.43.0/) (requires Aer 0.12.0 and IBMQ provider 0.20.2) and the [provider's NumPy <1.24 requirement](https://pypi.org/project/qiskit-ibmq-provider/0.20.2/). These replace incompatible Aer 0.13.0 and NumPy 1.24.3 pins. The nonexistent, unused `corsheaders==4.3.1` requirement was removed; the application already imports FastAPI's CORS middleware. The unused historical `mitiq==0.35.0` requirement was also removed: mitigation values in this backend are mock outputs, not a Mitiq implementation. Requiring it pulled in all Cirq providers and led pip to attempt incompatible old matplotlib source builds under Python 3.11. This does not remove any implemented mitigation function or establish real mitigation fidelity. See [backend dependency checks](https://github.com/aixaria0/nexus-quantum/actions/workflows/backend-verify.yml) for exact-revision installation and simulator-smoke evidence. Without an API key the parameter proposer runs in mock mode. The service is not the GitHub Pages application.

See the [architecture notes](README_AGENT_VQE.md) and [setup guide](SETUP_AGENT_VQE.md) for historical design context; their original descriptions of the proposed system should be read alongside the evidence boundary above.

## Repository layout

- `backend/qlf_math/` — Lean 4 theorem source
- `backend/backend/` — experimental numerical policy, circuit and streaming code
- `backend/main_agent_vqe.py` — experimental service entry point
- `frontend/` — experimental frontend sources
- `index.html` — static browser preview
- `.github/workflows/` — verification and deployment workflows

**Aria Fani** | [AixAria](https://github.com/aixaria0)
