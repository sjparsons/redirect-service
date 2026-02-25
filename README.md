# redirect-service

A minimal Docker service that responds with **301 Moved Permanently** to every request, sending clients to a configurable URL. Single Go binary on a scratch image for a small, fast container.

## Configuration

| Variable       | Required | Default               | Description                       |
| -------------- | -------- | --------------------- | --------------------------------- |
| `REDIRECT_URL` | No       | `https://example.com` | Destination URL for all redirects |

## Run with Docker

```bash
# Build
docker build -t redirect-service .

# Run (host port 80 → container 8080)
docker run --rm -p 80:8080 -e REDIRECT_URL=https://your-destination.com redirect-service
```

All paths (`/`, `/foo`, etc.) redirect to the same `REDIRECT_URL`.

## Run locally (no Docker)

```bash
REDIRECT_URL=https://your-destination.com go run .
```

Listens on `http://localhost:8080`.

## Test

```bash
# After starting the container or server:
curl -v http://localhost:8080/

# Expect: 301 Moved Permanently and a Location header
```

Quick status check:

```bash
curl -sI -o /dev/null -w '%{http_code} %{redirect_url}\n' http://localhost:8080/
# e.g. 301 https://your-destination.com
```

## Build and push to GCP (GitHub Actions)

The workflow builds the image and pushes it to **Google Artifact Registry** on every push to `main`. Deploy from that image as needed (e.g. Cloud Run, GKE).

**One-time setup:** run the script below (set `PROJECT_ID` first). Then add repo secrets: `GCP_PROJECT_ID` (your project ID) and `GCP_SA_KEY` (entire contents of `key.json`). Delete `key.json` when done.

```bash
export PROJECT_ID=your-gcp-project
gcloud config set project $PROJECT_ID
gcloud services enable artifactregistry.googleapis.com
gcloud artifacts repositories create redirect-service --repository-format=docker --location=us-central1 2>/dev/null || true
gcloud iam service-accounts create github-actions-redirect --display-name="GitHub Actions" 2>/dev/null || true
sleep 15
gcloud artifacts repositories add-iam-policy-binding redirect-service --location=us-central1 \
  --member="serviceAccount:github-actions-redirect@${PROJECT_ID}.iam.gserviceaccount.com" \
  --role=roles/artifactregistry.writer
gcloud iam service-accounts keys create key.json --iam-account=github-actions-redirect@${PROJECT_ID}.iam.gserviceaccount.com
```

Image after push: `us-central1-docker.pkg.dev/PROJECT_ID/redirect-service/redirect-service:latest` (and `:COMMIT_SHA`).

## License

MIT
