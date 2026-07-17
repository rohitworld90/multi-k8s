# multi-k8s

The [multi-container Fibonacci app](https://github.com/rohitworld90/multi-container-app)
moved from Docker Compose to **Kubernetes on GKE**: deployments and ClusterIP services
per component, an ingress in front, a PersistentVolumeClaim for Postgres, and a CI
pipeline that ships SHA-tagged images and rolls the deployments.

> Built in 2020. Kept as-is (aside from docs cleanup) as a snapshot of that work.

## Architecture

```
ingress ──► client deployment (React via Nginx)
        └─► server deployment (Express API) ──► redis deployment ◄── worker deployment
                                            └─► postgres deployment ── PVC
```

Each deployment gets its own ClusterIP service (`k8s/`); only the ingress is exposed.
The Postgres password is injected from a Kubernetes Secret (`secretKeyRef`) created
out-of-band — no credentials live in the manifests.

## Dev workflow

```bash
# local cluster with hot reload — skaffold rebuilds/syncs on change
skaffold dev
```

## CI/CD (`.travis.yml` + `deploy.sh`)

On every push to `master`, Travis CI:

1. Runs the client test suite in a container.
2. Builds each service image tagged with both `latest` and the git SHA.
3. Pushes to Docker Hub and applies the manifests, then
   `kubectl set image` with the SHA tag — so every deploy is traceable to a commit
   and rollbackable.

GKE auth used a service-account key that was AES-encrypted with Travis-managed keys
(the plaintext key was never committed; the encrypted blob has been dropped from the
tree during cleanup).
