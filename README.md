# Portfolio Website

My personal portfolio website, built with [Astro](https://astro.build) and [Tailwind CSS](https://tailwindcss.com).

## Getting started

```sh
pnpm install
pnpm run dev
```

## Scripts

| Command             | Action                                       |
| :------------------ | :------------------------------------------- |
| `pnpm install`      | Installs dependencies                        |
| `pnpm run dev`      | Starts local dev server at `localhost:4321`  |
| `pnpm run build`    | Build production site to `./dist/`           |
| `pnpm run preview`  | Preview your build locally                   |

## Deployment

Deploys run on the VPS `buba` via `~/portfolio/deploy.sh` (git pull, tag current image as `previous`, rebuild with `--pull-always`, restart, health check on `127.0.0.1:8081`). If the health check fails, `~/portfolio/rollback.sh` retags `previous` back to `latest`, restarts the service and checks health again.

Dependency updates (npm/pnpm and the Docker base images in `Dockerfile`) are proposed weekly by Renovate (see `renovate.json`), without automerge.

## License

[MIT](LICENSE)
