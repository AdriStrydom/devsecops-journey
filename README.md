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
## Day 11:Pinning Github Actions to commit SHAs
Tags like '@v4' are mutable: whoever controls the action repo can move the tag to different code, and my pipeline would run it with my permissions and signing identity. That is the same supply-chain risk this project signs images against, applied to my own CI.

### What changed
- Every 'uses:' in 'ci.yml' and 'verify.yml' now pins a full 40-character commit SHA, with the version kept as a comment, e.g. 'actions/checkout@11d5960a326750d5838078e36cf38b85af677262 # v4'
SHAs resolved from the source with 'git ls-remote --tags', preferring the peeled '^{}' commit for annotated tags, never copied by hand
- 'sigstore/cosign-installer' a '@v3' in CI and '@v4.1.4' in Verify; both are now the same pinned 'v4.1.4', so signingand verifying use the identical tool
- Added '.github/dependabot.yml' (github-actions, weekly) so pinned SHAs get update PRs instead of silently going stale

### Verified
- CI: completed / success on the pinned actions (build, scan, sign)
- Verify image: completed / success against ':latest'
