import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]


class StaticContractTests(unittest.TestCase):
    def test_page_uses_subpath_assets_and_accessible_controls(self):
        html = (ROOT / "index.html").read_text()
        self.assertIn('href="/rickroll/styles.css"', html)
        self.assertIn('src="/rickroll/app.js"', html)
        self.assertIn('<button class="play" id="play" type="button">', html)
        self.assertIn('href="https://github.com/DesertDust/rickroll"', html)
        self.assertIn('rel="noopener noreferrer"', html)
        self.assertIn('aria-labelledby="title"', html)

    def test_no_third_party_resource_loads_before_interaction(self):
        html = (ROOT / "index.html").read_text()
        self.assertNotIn("youtube", html.lower())
        self.assertNotIn("<iframe", html.lower())
        self.assertNotIn('src="http', html.lower())
        script = (ROOT / "app.js").read_text()
        self.assertIn("youtube-nocookie.com", script)

    def test_nginx_is_read_only_and_rejects_unsafe_methods(self):
        config = (ROOT / "nginx.conf").read_text()
        self.assertIn("if ($request_method !~ ^(GET|HEAD)$) { return 403; }", config)
        for header in (
            "Content-Security-Policy",
            "X-Content-Type-Options",
            "X-Frame-Options",
            "Referrer-Policy",
            "Permissions-Policy",
        ):
            self.assertIn(header, config)

    def test_manifest_is_hardened_and_path_scoped(self):
        manifest = (ROOT / "deploy" / "k8s.yaml").read_text()
        self.assertIn("replicas: 2", manifest)
        self.assertIn("readOnlyRootFilesystem: true", manifest)
        self.assertIn("allowPrivilegeEscalation: false", manifest)
        self.assertIn("automountServiceAccountToken: false", manifest)
        self.assertIn("seccompProfile: {type: RuntimeDefault}", manifest)
        self.assertIn("path: /rickroll", manifest)
        self.assertIn("policyTypes: [Ingress, Egress]", manifest)
        self.assertIn("app.kubernetes.io/name: traefik", manifest)


if __name__ == "__main__":
    unittest.main()
