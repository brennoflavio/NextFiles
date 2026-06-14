import json
import unittest
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
def read_text(path): return (ROOT / path).read_text(encoding="utf-8")
class ProjectContractTests(unittest.TestCase):
    def test_identity_and_minimal_permissions(self):
        manifest = json.loads(read_text("manifest.json.in"))
        self.assertEqual(manifest["name"], "nextfiles.cloudsite")
        self.assertEqual(manifest["title"], "NextFiles")
        self.assertEqual(manifest["version"], "0.1.0")
        self.assertEqual(manifest["architecture"], "$ENV{ARCH}")
        self.assertEqual(manifest["framework"], "$ENV{CLICK_FRAMEWORK}")
        self.assertIn("nextfiles", manifest["hooks"])
        apparmor = read_text("nextfiles.apparmor")
        self.assertIn('"accounts"', apparmor)
        self.assertIn('"networking"', apparmor)
        self.assertNotIn("unconfined", apparmor)
        self.assertNotIn("template", apparmor)
    def test_online_accounts_providers_are_declared(self):
        accounts = read_text("nextfiles.accounts")
        self.assertIn('"provider": "nextcloud"', accounts)
        self.assertIn('"provider": "owncloud"', accounts)
        self.assertIn("Use this Nextcloud account for NextFiles.", accounts)
    def test_runtime_files_and_docs_exist(self):
        for path in ["qml/Main.qml", "qml/pages/HomePage.qml", "qml/pages/AccountSelectionPage.qml", "qml/pages/LanguageSelectionPage.qml", "qml/pages/AboutPage.qml", "assets/logo.svg", "assets/openstore-banner.svg", "README.md", "CHANGELOG.md", "LICENSE"]:
            self.assertTrue((ROOT / path).exists(), path)
        self.assertIn("AndroidNextcloudFilesReference", read_text("README.md"))
if __name__ == "__main__": unittest.main()
