set -euo pipefail
mkdir -p evidence
for i in {1..100}; do
  if (( i % 6 == 1 )); then kubectl -n argocd annotate application exam-web argocd.argoproj.io/refresh=hard --overwrite; fi
  version=$(kubectl -n devops16 get deployment demo-web -o jsonpath='{.spec.template.spec.containers[0].env[0].value}' 2>/dev/null || true)
  status=$(kubectl -n argocd get application exam-web -o jsonpath='{.status.sync.status}/{.status.health.status}')
  echo "$version $status"
  if [[ "$version" = "$2" && "$status" = Synced/Healthy ]]; then break; fi
  sleep 6
done
test "$version" = "$2" && test "$status" = Synced/Healthy || exit 1
kubectl -n devops16 rollout status deployment/demo-web
test "$(kubectl -n devops16 get deploy demo-web -o jsonpath='{.status.readyReplicas}')" = "$3"
{
 kubectl -n argocd get application exam-web
 kubectl -n argocd get application exam-web -o jsonpath='{.status.sync.revision}'
 echo
 kubectl -n devops16 get deploy,rs,pods,svc
 kubectl -n devops16 exec deployment/demo-web -- wget -qO- http://demo-web/
} | tee "evidence/$1.txt"
grep -Fq "version=$2" "evidence/$1.txt"
kubectl -n monitoring16 port-forward svc/grafana 13000:3000 >/dev/null &
graf=$!
kubectl -n monitoring16 port-forward svc/prometheus 19090:9090 >/dev/null &
prom=$!
trap 'kill "$graf" "$prom" || true' EXIT
sleep 5
if [ "$1" = first ];then
 jq '{dashboard: .,overwrite:true}' verification/dashboard.json | curl -fsS -u admin:admin -H 'Content-Type: application/json' --data-binary @- http://127.0.0.1:13000/api/dashboards/db
fi
sleep 80
for n in 0 1; do
  expr=$(jq -r ".panels[$n].targets[0].expr" verification/dashboard.json)
  curl -fsSG http://127.0.0.1:19090/api/v1/query --data-urlencode "query=$expr" | tee "evidence/$1-$n.json" | jq .
done
curl -fsSG http://127.0.0.1:19090/api/v1/query --data-urlencode 'query=up{job="kubelet"}' | jq .
python3 -m pip install -q selenium
python3 verification/shot.py "$1"

