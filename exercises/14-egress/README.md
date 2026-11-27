# Lab 14 — Configure a Cilium egress gateway

**Environment:** `cilium` | **Mode:** guided tutorial, no timer.

## 1. Prepare the environment

Open [Ubuntu 24.04 multi-node playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a full disposable Ubuntu VM. Follow the matching complete setup block in the [environment guide](../../environments/README.md). Only use disposable training infrastructure.

**Starting state:** Setup creates allowed in ckne-14 and an external Docker nginx container named ckne14-target. Its IP is saved in target.txt. The dedicated Cilium profile enables egress gateway support.

From the repository root, with host tools installed:

```bash
./lab.sh env cilium --yes
```


```bash
./lab.sh setup 14 --yes
kubectl config current-context
./lab.sh shell 14
```

The lab shell starts in this exercise directory, with `k` scoped to namespace `ckne-14`. Use normal `kubectl -n ckne-14` outside that shell.

## 2. Your task

Route the client's external traffic through a selected worker and verify source NAT.

1. Select one worker node and label it ckne-egress=true; ensure no other worker carries that label.
2. Create a cluster-scoped CiliumEgressGatewayPolicy named ckne-egress, selecting role=allowed in ckne-14 and the external target IP from target.txt as a /32 destination.
3. Select the gateway using the ckne-egress=true node label.
4. Verify HTTP reaches the external target and inspect its nginx access log to confirm the source IP is the selected gateway node's internal IP.

Use the existing resources unless the task explicitly asks you to create new ones. Do not run the reference solution until you have attempted the question.

## 3. Useful investigation commands

These are inspection examples, not an automated answer. Run them one at a time in the lab shell; commands referring to resources you have not created yet may return NotFound.

```bash
kubectl get nodes -o wide --show-labels
k get pod allowed -o wide --show-labels
cat target.txt
kubectl get ciliumegressgatewaypolicies
docker logs --tail 10 ckne14-target
```

## 4. Check your progress

The automated checker evaluates:
- At least one gateway node selected
- Policy ckne-egress exists
- External HTTP works
- Target logs gateway node source IP

From the exercise directory (including the lab shell):

```bash
./check.sh --verbose
```

Or from the repository root:

```bash
./lab.sh check 14 --verbose
```

PASS = objective satisfied; TODO = work remains; BLOCKED = missing prerequisite or timeout. An initial incomplete result is normal. Repeat checks after each change.

## 5. If stuck

From the repository root:

```bash
./lab.sh hint 14
./lab.sh solution 14
```

The reference solution teaches individual commands and a short memory aid. You do not need to memorize automation pipelines.

## 6. Finish or repeat

Exit the lab shell before running these commands from the repository root:

```bash
./lab.sh cleanup 14 --yes
# To restart instead:
# ./lab.sh reset 14 --yes
```

## Limitations and manual verification

Requires Docker, external target access and suitable kernel support. Checker selects the first labeled node, so manually verify exactly one worker is labeled and the policy scope is correct. This checker sends test HTTP traffic.

The setup and examples are development recipes; live KodeKloud compatibility has not been comprehensively tested. Passing the automated checks does not replace the manual criteria listed above.
