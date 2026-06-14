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
        self.assertEqual(manifest["version"], "0.0.1")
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
        for path in ["qml/Main.qml", "qml/pages/HomePage.qml", "qml/pages/AccountSelectionPage.qml", "qml/pages/SettingsPage.qml", "qml/pages/LanguageSelectionPage.qml", "qml/pages/AboutPage.qml", "qml/backend/AuthCore.js", "qml/backend/AccountSessionAdapter.qml", "qml/backend/FilesApiClient.qml", "qml/backend/FilesController.qml", "scripts/desktop-test.sh", "assets/logo.svg", "assets/openstore-banner.svg", "README.md", "CHANGELOG.md", "LICENSE"]:
            self.assertTrue((ROOT / path).exists(), path)
        self.assertIn("AndroidNextcloudFilesReference", read_text("README.md"))
        self.assertIn('appVersion: "0.0.1"', read_text("qml/pages/AboutPage.qml"))
        self.assertIn('Version %1', read_text("qml/pages/AboutPage.qml"))
    def test_online_accounts_flow_contract(self):
        account_page = read_text("qml/pages/AccountSelectionPage.qml")
        qrc = read_text("qml/qml.qrc")
        self.assertIn('appApplicationId: "nextfiles.cloudsite_nextfiles"', account_page)
        self.assertIn('nextcloudServiceId: "nextfiles.cloudsite_nextfiles_nextcloud"', account_page)
        self.assertIn('owncloudServiceId: "nextfiles.cloudsite_nextfiles_owncloud"', account_page)
        self.assertIn("service-not-enabled", account_page)
        self.assertIn("Open Ubuntu Touch System Settings > Accounts", account_page)
        self.assertIn("function clearSelectedAccount()", account_page)
        self.assertIn("clearSelectedAccount()", account_page)
        self.assertNotIn('selectedService.updateServiceEnabled(true)', account_page)
        self.assertIn('page.commitServerUrlInput("authenticate")', account_page)
        self.assertIn("<file>backend/AuthCore.js</file>", qrc)
        self.assertIn("<file>backend/AccountSessionAdapter.qml</file>", qrc)
    def test_desktop_test_and_api_contract(self):
        main = read_text("main.cpp")
        script = read_text("scripts/desktop-test.sh")
        api = read_text("qml/backend/FilesApiClient.qml")
        qrc = read_text("qml/qml.qrc")
        self.assertIn("NEXTFILES_DESKTOP_TEST_AUTH", main)
        self.assertIn("NEXTCLOUD_TEST_SERVER", main)
        self.assertIn("NEXTNEWS_TEST_SERVER", script)
        self.assertIn("/remote.php/dav/files/", api)
        self.assertIn("PROPFIND", api)
        self.assertIn("<file>backend/FilesApiClient.qml</file>", qrc)
        self.assertIn("<file>backend/FilesController.qml</file>", qrc)
    def test_home_top_bar_contract(self):
        home = read_text("qml/pages/HomePage.qml")
        self.assertIn("contents: RowLayout", home)
        self.assertIn('placeholderText: i18n.tr("Search")', home)
        self.assertIn('iconName: "reload"', home)
        self.assertIn("OpacityMask", home)
        self.assertIn("accountAvatarSource", home)
if __name__ == "__main__": unittest.main()
