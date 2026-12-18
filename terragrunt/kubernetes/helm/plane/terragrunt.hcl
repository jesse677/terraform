terraform {
    source = "../../../../modules/kubernetes/helm-release"
}

include "root" {
    path = find_in_parent_folders("root.hcl")
}

# Plane (makeplane/plane-ce) - self-hosted Jira/Linear-style issue tracker.
# Single chart bundles postgres, redis, rabbitmq and minio alongside the app
# tiers, so unlike civic-radar this needs only one module: the chart takes
# the generated passwords directly (env.pgdb_password, env.secret_key,
# env.live_server_secret_key, rabbitmq.default_password, minio.root_password)
# rather than requiring a separate Secret this module hands off to.
# Reads PLANE_* vars from .env in this directory.
inputs = {
    name             = "plane"
    namespace        = "plane"
    repository       = "https://helm.plane.so/"
    chart            = "plane-ce"
    chart_version    = "1.8.5"
    create_namespace = true
    timeout          = "600"
    cleanup_on_fail  = true

    values = [
        file("values.yml")
    ]

    set_sensitive = [
        {
            name  = "env.pgdb_password"
            value = get_env("PLANE_PG_PASSWORD")
        },
        {
            name  = "env.secret_key"
            value = get_env("PLANE_SECRET_KEY")
        },
        {
            name  = "env.live_server_secret_key"
            value = get_env("PLANE_LIVE_SECRET_KEY")
        },
        {
            name  = "rabbitmq.default_password"
            value = get_env("PLANE_RABBITMQ_PASSWORD")
        },
        {
            name  = "minio.root_password"
            value = get_env("PLANE_MINIO_PASSWORD")
        }
    ]
}
