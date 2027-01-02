# CKNE practice labs

**Killercoda users:** see the [separate Killercoda environment setup files](environments/killercoda/README.md) for preconfigured playgrounds. Do not run the Ubuntu/Kind bootstrap on an existing Killercoda cluster.

22 independent, curriculum-mapped learning exercises with a KodeKloud-style terminal checker. These are original study scenarios, not actual examination questions or an official course. No timer. Learn, retry, read hints, then repeat without hints.

**Status:** initial development release. Shell syntax, manifest YAML parsing and mocked checker behavior are tested locally; no live Kubernetes, Docker or KodeKloud tests have been performed. The advanced exercises have documented prerequisites and limitations. See [environment guide](environments/README.md) before starting.

## Cilium coursework — START HERE

**[50 guided labs + 20 exam-style challenges](coursework/cilium/README.md).** This is the main progressive Cilium learning path. Use the existing Cilium environment and work through F01–F50 before E01–E20. The older beginner mini-labs below are retained as a prototype.

## Targeted exam revision

[Maglev — four progressive exercises](exam-revision/maglev/README.md): one easy lab and three exam-style labs, with one-command KillerCoda setup and separate solutions.

[BGP — three exam-style exercises](exam-revision/bgp/README.md): eBGP peering, selective advertisements and troubleshooting, with one-command KillerCoda setup.

## DNS troubleshooting coursework

**[12 progressive DNS labs](coursework/dns/README.md).** Start with resolver inspection, then Service DNS, CoreDNS, headless Services, network policy and multi-fault exam-style recovery. Reuse the standard Kubernetes playground.

## Earlier Cilium beginner mini-labs (prototype)

**[Start here for hands-on Cilium practice](cilium-labs/README.md).** Ten short guided drills on one existing Cilium cluster, with simple live checks and no answer files. Complete these before attempting the full Cilium exercises if the original labs feel too difficult.

## Which KodeKloud playground should I open?

**[Setup guide: all 22 exercises, playground links and exact setup commands](SETUP.md)**. Start here before opening a playground. The guide distinguishes standard Kubernetes, Ubuntu/Docker/Kind and Istio environments, and flags labs needing extra infrastructure.

## Start here: Service troubleshooting

Open a disposable KodeKloud Kubernetes multi-node playground (or another test cluster). Ensure Python 3 and kubectl are present. Clone this repository or unpack the ZIP, then:

```bash
./lab.sh preflight
./lab.sh list
./lab.sh env standard --yes
./lab.sh setup 09 --yes
./lab.sh question 09
./lab.sh check 09
```

Work directly with kubectl in namespace `ckne-09`, or start a lab shell:

```bash
./lab.sh shell 09
# Now in the exercise directory, namespace is $ns and k is kubectl -n "$ns".
k get svc,pod,endpointslice
exit
./lab.sh check 09 --verbose
```

Each check runs independently against the actual resources or requested answer files. `PASS` is satisfied, `TODO` needs work, `BLOCKED` indicates a missing tool/CRD or a timeout. The checker returns nonzero until every automated criterion passes; it never changes resources. Pattern-based evidence checks and configuration checks are not equivalent to a full end-to-end test. A completed exercise is not a prediction of the certification score.

## Commands

```bash
./lab.sh question 09             # task and checklist (no answer)
./lab.sh hint 09                 # guidance
./lab.sh check 09 --verbose       # per-criterion feedback and total
./lab.sh path 09                 # location for any answer files
./lab.sh shell 09                # lab shell, exit to return
./lab.sh solution 09             # view reference answer
./lab.sh solve 09 --yes          # apply reference answer (when automated)
./lab.sh cleanup 09 --yes        # delete lab resources
./lab.sh reset 09 --yes          # clean and recreate
```

Run commands from the repository root. `--yes` acknowledges that the cluster is disposable. `shell` launches a normal Bash shell with helpers and can modify the cluster if you run commands. Keep work in the lab namespace. Files such as `answer.env`, `capture.txt` and `trace.json` must be saved inside the exercise directory. Avoid committing generated files or secrets. Questions intentionally don't reveal the solution unless requested. The repository is public; clone it directly from GitHub.

## Recommended study order — all 22 exercises

Work through these in sequence rather than numerical order. Start with familiar Kubernetes networking, then learn Cilium and progress to specialist environments. Group exercises by profile to avoid unnecessary cluster rebuilds. Clean up each exercise before starting the next.

| Order | Exercise | Topic | Environment profile |
|---:|---:|---|---|
| 1 | 09 | Service troubleshooting | standard |
| 2 | 06 | Layer 4 Services | standard |
| 3 | 10 | Endpoints and readiness | standard |
| 4 | 08 | CoreDNS | standard |
| 5 | 03 | Linux packet troubleshooting | standard |
| 6 | 01 | Cilium installation | bare |
| 7 | 02 | IPAM and CIDR allocation | cilium |
| 8 | 04 | Pod connectivity | cilium |
| 9 | 07 | kube-proxy replacement | cilium |
| 10 | 16 | Network policies | cilium |
| 11 | 22 | Hubble traffic auditing | cilium |
| 12 | 11 | Gateway API | cilium |
| 13 | 18 | Gateway TLS | cilium |
| 14 | 20 | Prometheus network metrics | cilium |
| 15 | 14 | Egress gateways | cilium |
| 16 | 17 | WireGuard encryption | cilium |
| 17 | 05 | Multus secondary interfaces | multus |
| 18 | 13 | BGP advertisements | bgp |
| 19 | 15 | ClusterMesh | multicluster |
| 20 | 19 | Istio authentication/authorisation | istio |
| 21 | 21 | Distributed tracing | istio |
| 22 | 12 | Inference routing | inference |

**Playground sequence:** Kubernetes multi-node → Ubuntu/Docker/Kind → Istio → Ubuntu/Docker/Kind for inference. See [SETUP.md](SETUP.md) for direct playground links and exact setup commands. Labs 13, 21 and 12 require additional infrastructure; they can be deferred if blocked.

This is a recommended learning sequence, not official exam ordering. The mapping follows the 22 competencies grouped in the five published CKNE domains: core infrastructure and CNI (15%), services/DNS (25%), advanced traffic (20%), network security/policy (25%) and observability (15%). Source: https://training.linuxfoundation.org/kubernetes-network-engineer-program/ and https://www.cncf.io/training/certification/ckne/.

## Clone this repository

```bash
git clone https://github.com/bmcnultybmn/ckne-practice-labs.git
cd ckne-practice-labs
```
