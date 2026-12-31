# My DevSecOps Journey
Day 1 - Setup Complete
-Installed VS Code
-Installed Git and GitHub
-Installed WSL2 Ubuntu
-Installed Docker
-Ran hello-world container
Goal: Become a DevSecOps Engineer

Day 2 - Linux Basics
- Permissions rwx and chmod +x
- Ran my first bash script
-pwd ls cd mkdir touch cat cp mv rm
Day 3: Docker nginx, ports, exec, logs, volumes
Day 4: Dockerfile, build own image, tags v2
Day 5: Trivy scan, nginx:alpine, 241MB to 1.2MB, 0 CRITICAL
Day 6: Docker Compose web + Redis, service discovery
Day 7: Secrets via .env and .gitignore, Redis NOAUTH test
Day 8: Github Actions CI, auto docker build on push
Day 9: Trivy in CI, pipeline fails on CRITICAL
Day 10: README update
![CI](https://github.com/AdriStrydom/devsecops-journey/actions/workflows/ci.yml/badge.svg)
Day 11: Publish to GHCR, docker pull ghcr.io/adristrydom/devsecops-journey:latest
Day 12: Non-root nginx (uidd 101), port 8080, HEALTHCHECK healthy
Day 12: Non-root nginx (uid 101), port 8080, HEALTHCHECK healthy

### Day 18 - Verification gate
Built '.github/workflows/verify.yml'/ a seperate manual workflow
('workflow_dispatch') that acts as a deploy gate. Did NOT edit 'ci.yml'.

It takes an image as input (defaults to my signed GHCR image) and runs:
1. 'cosign verify' - checks the image signature
2. 'cosign verify-attestation --type spdxjson' - checks the SBOM attestation
3. 'cosign verify-attestation --type slsaprovenance1' - checks provenance

All three pin '--certificate-identity' to my CI workflow and '--certificate-oidc-issuer' to GitHub Actions, so only images signed by my pipeline pass. Output sent to '/dev/null', only pass/failmatters.

The 'Deploy' step is just an 'echo' for now. It only runs if every check above it passes, because GitHub stops the job at the first failure.

### Tested both ways

- My signed image: all checks green, Deploy ran green
- 'docker.io/library/nginx-latest' (unsigned): failed at Verify signature, Deploy never ran
 
Lesson: signing is useless without verification. The gate is what turns a signature into actual protection.
