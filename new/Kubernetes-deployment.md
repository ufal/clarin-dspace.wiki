> 📝 **This page needs a review** at least a link to https://github.com/ufal/dspace-k8s and removal of non working links

# Documentation WiP
* https://github.com/dataquest-dev/kb/blob/0d99a7f0bd0e4aea374f5948d00582a8eb90b049/dspace-kubernetes/rancher/README.md


# DSpace 7 – Kubernetes
Download config files from: https://dtqst.sharepoint.com/:f:/r/sites/FAL-CLARINDSpace/Shared%20Documents/General/[Kubernetes](https://dtqst.sharepoint.com/:f:/r/sites/FAL-CLARINDSpace/Shared%20Documents/General/Kubernetes?csf=1&web=1&e=QmNGmE)?csf=1&web=1&e=QmNGmE

## Current State

Application Pod (`dspace-deploy` Deployment) with 3 containers in ONE pod:
1. Angular UI (SSR) on container port 4000
2. REST API (Tomcat/Spring Boot) on container port 8080
3. Solr (standalone) on container port 8983

## Persistence:
- Postgres: PVC (5Gi) created automatically by the StatefulSet
- Solr: NOT persistent (emptyDir) – indexes rebuilt each restart

## Service Exposure:
- Single `dspace-service` (NodePort) mapping all three ports:
  - UI: NodePort 30400 → 4000
  - REST: NodePort 30808 → 8080 (API base path `/server`)
  - Solr: NodePort 31883 → 8983 (Solr admin UI base `/solr`)

## Config:
- `dspace-configmap.yaml` supplies `local.cfg`, Angular `environment.prod.ts`, and SSR `config.yml`
- `solr.server` points to `http://localhost:8983/solr` because Solr runs in the same pod
- CORS origins include the host reverse proxy port (81) and localhost dev values

## Deploy
```bash
./deploy.sh
kubectl get pods -n dspace -w
```
Wait until both pods show `Running` (Postgres + dspace-deploy). Give an extra 2–3 minutes after all container show Ready before testing to let migrations and indexing complete.

To verify Postgres persistence after a pod restart (note StatefulSet pod name `postgres-0`):
```bash
kubectl -n dspace delete pod postgres-0
kubectl -n dspace get pods -w
kubectl -n dspace get pvc | grep postgres-data
```

If you need to reset everything:
```bash
minikube delete
./deploy.sh
```

## Create admin
```bash
kubectl exec -n dspace -it <POD-NAME> -c dspace -- /bin/bash
cd /dspace/bin
./dspace create-administrator
kubectl rollout restart deployment/dspace-deploy -n dspace
```

## Access Options
### A. Direct NodePort
Find the node IP:
```bash
minikube ip
```
Then:
- UI:   `http://<node-ip>:30400/`
- REST: `http://<node-ip>:30808/server/`
- Solr: `http://<node-ip>:31883/solr/`

### B. Host NGINX Reverse Proxy (Port 81 Consolidation)
Example snippet (adjust `<node-ip>`):
```nginx
upstream dspace_frontend { server 192.168.49.2:30400; }
upstream dspace_backend { server 192.168.49.2:30808; }
upstream dspace_solr { server 192.168.49.2:31883; }

server {

    listen 81;
    server_name dev-10.pc;
    root /var/www/html;

    client_max_body_size        3000M;
    proxy_connect_timeout       600;
    proxy_send_timeout          600;
    proxy_read_timeout          600;
    send_timeout                600;

    # Common headers (safe only if no 'include proxy_params' anywhere below)
    proxy_http_version 1.1;
    proxy_set_header Connection "";
    proxy_set_header Host              $http_host;
    proxy_set_header X-Forwarded-Host  $http_host;
    proxy_set_header X-Forwarded-Port  $server_port;
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_set_header Forwarded "host=$http_host;proto=$scheme;port=$server_port";
    proxy_set_header X-Real-IP         $remote_addr;
    proxy_set_header X-Forwarded-For   $proxy_add_x_forwarded_for;

    location /server/ { proxy_pass http://dspace_backend; }
    location / { proxy_pass http://dspace_frontend; }
    location /solr/ { proxy_pass http://dspace_solr/solr/; }
}
```

## Browse:
```
http://dev-10.pc:81/
http://dev-10.pc:81/server
http://dev-10.pc:81/solr
```

## Rancher cloud
create file kubeconfig.yaml and replace with actual token value
```yaml
apiVersion: v1
kind: Config
clusters:
- name: "kuba-cluster"
  cluster:
    server: "https://rancher.cloud.e-infra.cz/k8s/clusters/c-m-qvndqhf6"

users:
- name: "kuba-cluster"
  user:
    token: ""


contexts:
- name: "kuba-cluster"
  context:
    user: "kuba-cluster"
    cluster: "kuba-cluster"

current-context: "kuba-cluster"
```

to deploy on rancher use following commands but the namespace in `kustomization.yaml` and in the `kubectl apply` must match:
```cmd
set KUBECONFIG= path/to/kubeconfig.yaml
kubectl apply -k ./ -n misutka-ns

kubectl get all -n misutka-ns
kubectl get pods -n misutka-ns
```
