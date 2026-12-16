# Контрольная работа № 4. Развёртывание через Argo CD

В каталоге k8s находятся Deployment и Service для demo-web. Объект exam-web в argocd/application.yml отслеживает ветку main и направляет изменения в пространство имён devops16. Для первого выпуска нужна одна реплика версии 1.0.0, для второго — две реплики версии 1.2.0-vedzizhev.

## Проверка в учебном кластере

После создания репозитория через Terraform и публикации начальной версии проверьте контекст k3d-devops15 и готовность Argo CD.

    kubectl config current-context
    kubectl get nodes
    kubectl create namespace devops16
    kubectl -n devops16 apply --dry-run=server -f k8s/
    kubectl apply -f argocd/application.yml
    kubectl -n argocd get application exam-web
    kubectl -n devops16 get deploy,rs,pods,svc
    kubectl -n devops16 exec deployment/demo-web -- wget -qO- http://demo-web/

Ресурсы из k8s создаёт Argo CD. После выхода второй версии дождитесь двух готовых реплик. В отдельном учебном пространстве можно проверить самовосстановление.

    kubectl -n devops16 scale deployment/demo-web --replicas=1
    kubectl -n devops16 get deployment demo-web -w

При включённом selfHeal контроллер должен вернуть две реплики без нового коммита. Сравните SHA в Argo CD и Git до и после проверки.

