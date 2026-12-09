# Docker refresher — 20 practical CKNE prerequisite exercises

## Step 0 — Playground
Use the [Killercoda Docker playground](https://killercoda.com/playgrounds/scenario/docker). If that scenario is unavailable, use the [Ubuntu playground](https://killercoda.com/playgrounds/scenario/ubuntu) with Docker Engine installed. Use a disposable environment, not a production host. Verify `docker info` succeeds and `curl --version` is available. You do not need Kubernetes.

## Step 1 — Download and setup
Paste this block into the terminal. Commands are separate, not chained.

```bash
mkdir -p ~/docker-revision
cd ~/docker-revision
wget -O setup.sh https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/docker-revision/setup.sh
wget -O check.sh https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/docker-revision/check.sh
bash setup.sh
```

Setup pulls nginx:alpine and busybox:1.36, creates an intentionally failed container called ckne-docker-broken, and prepares a Dockerfile and sample website. Work in ~/docker-revision. The tasks are cumulative; mark each one before moving on. Docker documentation is allowed. No solution commands are provided.

## Questions

### A — Basic operations and inspection

**01 — Container discovery**

Save the output of listing all containers, including stopped containers, to 01.txt. It must include ckne-docker-broken.

Target: 3 minutes.

**02 — Image discovery**

Save a list of local Docker images to 02.txt. It must include nginx:alpine and busybox:1.36.

Target: 3 minutes.

**03 — Start a container**

Run nginx:alpine in detached mode, with container name ckne-docker-web. Do not publish ports yet.

Target: 3 minutes.

**04 — Run a command inside a container**

Execute a command inside ckne-docker-web to read /etc/os-release. Save stdout to 04.txt.

Target: 3 minutes.

**05 — Investigate a failed container**

Retrieve the logs of ckne-docker-broken and save them to 05.txt. Retrieve its exit code using Docker inspection and save only the numeric code to 05-exit.txt.

Target: 3 minutes.

**06 — Inspect container networking**

Use Docker inspection to save the IPv4 address of ckne-docker-web on the default bridge network to 06.txt. Save only the address.

Target: 3 minutes.

**07 — Inspect the default bridge**

Save Docker's JSON inspection output for the network named bridge to 07.json.

Target: 3 minutes.

### B — Networking (priority for CKNE)

**08 — Create a user-defined network**

Create a bridge network called ckne-docker-net with subnet 172.30.50.0/24. If this overlaps an existing network, use a fresh playground.

Target: 5 minutes.

**09 — Connect an existing container**

Attach ckne-docker-web to ckne-docker-net without recreating it. Keep its default bridge connection for now.

Target: 5 minutes.

**10 — Create a client container**

Run busybox:1.36 in detached mode as ckne-docker-client on ckne-docker-net. Use a long-running command so it stays running.

Target: 5 minutes.

**11 — Container DNS and HTTP**

From inside ckne-docker-client, retrieve http://ckne-docker-web/ by container name, without using an IP address. Save the response body to 11.html.

Target: 5 minutes.

**12 — Remove a network attachment**

Disconnect ckne-docker-web from the default bridge network, leaving it attached to ckne-docker-net. Confirm client HTTP still works.

Target: 5 minutes.

**13 — Publish a port**

Recreate ckne-docker-web with nginx:alpine, attached to ckne-docker-net, publishing host TCP 18080 to container TCP 80. The host HTTP endpoint http://127.0.0.1:18080/ must work.

Target: 5 minutes.

**14 — Inspect published ports**

Use Docker's port-mapping command for ckne-docker-web and save output to 14.txt. It must show container TCP 80 mapped to host 18080.

Target: 5 minutes.

### C — Storage, images and troubleshooting

**15 — Bind mount**

Run a second nginx:alpine container named ckne-docker-peer on ckne-docker-net. Bind-mount the lab's site directory read-only at /usr/share/nginx/html. The client must retrieve the custom index page from the peer by name.

Target: 4 minutes.

**16 — Named volume**

Create volume ckne-docker-data. Run busybox:1.36 as ckne-docker-temp with that volume mounted at /data, write the text persistent into /data/proof.txt, and remove the container. The volume and file must survive.

Target: 4 minutes.

**17 — Build an image**

Build the supplied Dockerfile in the lab directory and tag the resulting image ckne-docker-site:v1.

Target: 4 minutes.

**18 — Run your built image**

Run ckne-docker-site:v1 as ckne-docker-build on ckne-docker-net. Do not use any mounts. The client must retrieve the custom index page by container name.

Target: 4 minutes.

**19 — Diagnose processes and resource usage**

Save Docker process listing for ckne-docker-web to 19-top.txt and a single non-streaming Docker stats snapshot for that container to 19-stats.txt.

Target: 4 minutes.

**20 — Cleanup**

Remove all six named lab containers, the ckne-docker-net network and ckne-docker-data volume. Keep the built image. Do not remove unrelated resources or run a system-wide prune.

Target: 4 minutes.

## Marking
From the lab directory run, for example:

```bash
bash check.sh 01
```

Replace 01 with the current exercise number. File-based checks confirm the requested evidence, not the exact command used. Network checks execute actual HTTP requests.

## Reset
For a completely fresh iteration, launch a fresh playground and repeat setup. Do not prune your entire Docker environment. Question 20 covers targeted cleanup.
