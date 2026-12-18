terraform {
    source = "../../../../modules/kubernetes/manifest"
}

include "root" {
    path = find_in_parent_folders("root.hcl")
}

# Works around a bug in the plane-ce 1.8.5 chart: Plane's own web frontend
# calls a handful of GET analytics endpoints (advance-analytics,
# advance-analytics-stats, advance-analytics-charts, workspace- and
# project-scoped) without the trailing slash Django's urls.py requires.
# Django correctly 301-redirects to the slash'd URL (confirmed by hitting
# the pod directly, bypassing Traefik) - but once that redirect passes back
# through the chart's own `plane-body-limit` Traefik middleware
# (buffering), Traefik turns it into a bare 500 instead of forwarding it.
# That's why the Analytics panel in the UI renders all-blank.
#
# Fix: catch these specific slash-less GET /api/workspaces/... requests at
# the Traefik edge, before they ever reach plane-api, and 301 them to the
# slash'd URL ourselves. The browser follows that (fetch/XHR follow
# redirects by default) straight into the chart's normal /api route, which
# handles the resulting slash'd request/plain-200-response fine - the bug
# only ever hit the buffering+redirect combination, not plain responses.
#
# Scoped to /api/workspaces specifically (not /api/v1, the PAT-based public
# API plane_client.py uses) to keep blast radius minimal. Priority is set
# explicitly higher than the chart's own /api PathPrefix route so this one
# wins for the paths it matches.
inputs = {
    manifests = yamldecode(file("manifests.yaml"))
}
