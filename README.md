# CKNE practice labs

22 independent, curriculum-mapped learning exercises with a KodeKloud-style terminal checker. These are original study scenarios, not actual examination questions or an official course. No timer. Learn, retry, read hints, then repeat without hints.

**Status:** initial development release. Shell syntax, manifest YAML parsing and mocked checker behavior are tested locally; no live Kubernetes, Docker or KodeKloud tests have been performed. The advanced exercises have documented prerequisites and limitations. See [environment guide](environments/README.md) before starting.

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

Run commands from the repository root. `--yes` acknowledges that the cluster is disposable. `shell` launches a normal Bash shell with helpers and can modify the cluster if you run commands. Keep work in the lab namespace. Files such as `answer.env`, `capture.txt` and `trace.json` must be saved inside the exercise directory. Avoid committing generated files or secrets. Questions intentionally don't reveal the solution unless requested. The repository is public-ready but is not itself published by the archive.

## Suggested order

Start with 09, 06, 10 and 08 to get used to the workflow. Then 01, 02, 04, 07, 16, 22, 11 and 18. Move to the advanced profiles after the first Cilium lab succeeds. The `list` command shows every exercise with the environment name. The mapping follows the 22 competencies grouped in the five published CKNE domains: core infrastructure and CNI (15%), services/DNS (25%), advanced traffic (20%), network security/policy (25%) and observability (15%). Source: https://training.linuxfoundation.org/kubernetes-network-engineer-program/ and https://www.cncf.io/training/certification/ckne/.

## Publish your own public copy

On a machine with Git and GitHub CLI, authenticated to the intended account:

```bash
git init -b main
git add .
git commit -m "Initial CKNE tutorial labs"
gh auth login
gh repo create ckne-practice-labs --public --source=. --remote=origin --push
```

Review the contents before publishing. This package contains no account credentials or personal details. Then use the URL GitHub returns with `git clone` in your KodeKloud environments.
