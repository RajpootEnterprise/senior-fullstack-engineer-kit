# 05. DevOps, Docker & CI/CD

## Container Best Practices
- **Multi-stage builds:** Keep production images small and free of build tools.
- **Non-root user:** Never run app containers as `root` in production.
- **Health checks:** Expose `/actuator/health` or `/healthz` for orchestrators.

## Included Files
- [`Dockerfile`](./Dockerfile) — Multi-stage Java/Maven production Dockerfile.
- [`ci.yml`](./ci.yml) — GitHub Actions CI workflow for build & test.