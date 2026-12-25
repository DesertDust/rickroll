# rickroll

A tiny, responsive web page dedicated to the internet's most dependable surprise.

Live: https://cloud.tomgiro.com/rickroll/

## What it does

- Presents an original, responsive 1980s-inspired tribute page
- Loads no third-party resources until the visitor chooses to play the official video
- Embeds the privacy-enhanced YouTube player after explicit interaction
- Supports keyboard navigation and reduced-motion preferences
- Ships with a strict Content Security Policy and a hardened, non-root container

## Run locally

```sh
podman build -t rickroll .
podman run --rm -p 8080:8080 rickroll
```

Open http://localhost:8080.

## Verify

```sh
python3 -m unittest discover -s tests -v
```

## Deployment

The included Kubernetes manifest deploys the static container behind the `/rickroll` path. The deployment script builds an immutable image, imports it into MicroK8s, applies the manifest, waits for rollout, and probes the live route.

```sh
./deploy/deploy_to_giro_k8s.sh
```

## License

MIT
