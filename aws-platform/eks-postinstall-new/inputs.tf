locals {
  inputs = {
    helm = {
      argo_rollouts    = "./eks-utilities/helm-values/argo-rollouts.yaml"
      argocd           = "./eks-utilities/helm-values/argocd.yaml"
      autoscale        = "./eks-utilities/helm-values/cluster-autoscaler.yaml"
      cert_manager     = "./eks-utilities/helm-values/cert-manager.yaml"
      efs              = "./eks-utilities/helm-values/efs-driver.yaml"
      elb_controller   = "./eks-utilities/helm-values/elb-controller.yaml"
      external_dns     = "./eks-utilities/helm-values/external-dns.yaml"
      falco            = "./eks-utilities/helm-values/falco.yaml"
      gitlab_runner    = "./eks-utilities/helm-values/gitlab-runner.yaml"
      jaeger           = "./eks-utilities/helm-values/jaeger.yaml"
      karpenter        = "./eks-utilities/helm-values/karpenter.yaml"
      kyverno          = "./eks-utilities/helm-values/kyverno.yaml"
      loki             = "./eks-utilities/helm-values/loki.yaml"
      logging          = "./eks-utilities/helm-values/logging-operator.yaml"
      mimir            = "./eks-utilities/helm-values/mimir.yaml"
      nginx_controller = "./eks-utilities/helm-values/nginx-controller.yaml"
      opencost         = "./eks-utilities/helm-values/opencost.yaml"
      prometheus       = "./eks-utilities/helm-values/prometheus.yaml"
      rancher          = "./eks-utilities/helm-values/rancher.yaml"
      headlamp         = "./eks-utilities/helm-values/headlamp.yaml"
      signoz           = "./eks-utilities/helm-values/signoz.yaml"
      traefik          = "./eks-utilities/helm-values/traefik.yaml"
    }

    manifests = {
      argocd                               = "./eks-utilities/manifests/argocd-ingress.yaml"
      event_tailer                         = "./eks-utilities/manifests/event-tailer.yaml"
      external_alb                         = "./eks-utilities/manifests/external-load-balance.yaml"
      flow                                 = "./eks-utilities/manifests/flow.yaml"
      grafana                              = "./eks-utilities/manifests/grafana-ingress.yaml"
      internal_alb                         = "./eks-utilities/manifests/internal-load-balance.yaml"
      karpenter                            = "./eks-utilities/manifests/karpenter"
      logging                              = "./eks-utilities/manifests/logging.yaml"
      output_loki                          = "./eks-utilities/manifests/output-loki.yaml"
      output_s3                            = "./eks-utilities/manifests/output-s3.yaml"
      rancher                              = "./eks-utilities/manifests/rancher-ingress.yaml"
      headlamp_ingress                     = "./eks-utilities/manifests/headlamp-ingress.yaml"
      headlamp_headlamp_clusterrolebinding = "./eks-utilities/manifests/headlamp-clusterrolebinding.yaml"
      signoz                               = "./eks-utilities/manifests/signoz-ingress.yaml"
    }
  }
}