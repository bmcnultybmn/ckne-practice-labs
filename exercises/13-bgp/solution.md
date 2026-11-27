# Reference solution — learn the steps

**Memory aid: Peer → Pool → Advertise → Routes.**

Start from the repository root with the exercise already set up. Open the lab shell:

```bash
./lab.sh shell 13
```

In this shell, `k` means kubectl scoped to the exercise namespace; files are saved in the exercise directory. Run each command separately and inspect its output. Do not memorize long shell scripts. Use the reference manifests as examples, and write your own YAML when repeating the lab.

## 1. Find node and router addresses

Provision the external FRR router on the Kind network, ASN 65002, with worker neighbors remote ASN 65001. See https://docs.cilium.io/en/stable/network/bgp-control-plane/.

```bash
kubectl get nodes -o wide
docker network inspect kind
```

## 2. Edit the supplied BGP template

Replace PEER_IP with the real router IPv4 address. Inspect BGP cluster, peer and advertisement configuration and the IP pool. No sed pipeline required.

```bash
cp bgp.yaml bgp-local.yaml
nano bgp-local.yaml
```

## 3. Apply and advertise

```bash
kubectl apply -f bgp-local.yaml
k label svc web advertise=ckne --overwrite
```

## 4. Verify

On the FRR router run show bgp summary and show bgp ipv4 unicast in vtysh. Remove bgp-local.yaml after practice.

```bash
kubectl -n kube-system exec ds/cilium -- cilium-dbg bgp peers
k get svc web -o wide
```

## Check your work

Exit the lab shell to return to the repository root.

```bash
exit
./lab.sh check 13 --verbose
```

**Limitations:** External FRR peer is a manual prerequisite. The checker covers Cilium-side advertisement; check the router manually.

The original automation remains in solve.sh; use `./lab.sh solve 13 --yes` only if you intentionally want to apply the automated reference answer on a disposable cluster. Manual commands have not been tested live on KodeKloud.
