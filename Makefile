.PHONY: up down reset validate

up:        ## Create the 3-worker lab cluster
	kind create cluster --config kind-cluster.yaml
	kubectl create namespace lab --dry-run=client -o yaml | kubectl apply -f -
	kubectl config set-context --current --namespace=lab

down:      ## Delete the lab cluster
	kind delete cluster --name lab

reset:     ## Remove everything from the lab namespace
	kubectl delete all,pdb,configmap --all -n lab

validate:  ## Schema-check every manifest (needs kubeconform)
	kubeconform -strict -summary exercises/*/*.yaml
