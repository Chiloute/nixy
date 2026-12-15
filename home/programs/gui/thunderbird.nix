# thunderbird-hardened.nix (home-manager)
{ pkgs, ... }:
{
  programs.thunderbird = {
    enable = true;
    package = pkgs.thunderbird.override {
      extraPolicies = {
        DisableAppUpdate = true; # géré par Nix
        DisableTelemetry = true;
        DisableFirefoxStudies = true;
        DisableFeedbackCommands = true;
        DisablePocket = true;
        DisableDefaultClientCheck = true;
        DisableSystemAddonUpdate = true;
        DontCheckDefaultClient = true;
        NoDefaultBookmarks = true;
        OfferToSaveLogins = false;
        PasswordManagerEnabled = false;
        DisableMasterPasswordCreation = false;
        DisableFormHistory = true;
        DisableProfileImport = true;
        DisableSecurityBypass = {
          InvalidCertificate = true;
          SafeBrowsing = true;
        };
        # Pas d'installation d'add-ons arbitraires
        ExtensionSettings = {
          "*".installation_mode = "blocked";
        };
        Certificates.ImportEnterpriseRoots = false;
        SanitizeOnShutdown = {
          Cache = true;
          Cookies = true;
          History = true;
          Sessions = true;
          SiteSettings = true;
          OfflineApps = true;
        };
        Preferences = {
          "mailnews.message_display.disable_remote_image" = {
            Value = true;
            Status = "locked";
          };
          "mail.phishing.detection.enabled" = {
            Value = true;
            Status = "locked";
          };
          "security.tls.version.min" = {
            Value = 3;
            Status = "locked";
          }; # TLS 1.2 min
          "security.ssl.require_safe_negotiation" = {
            Value = true;
            Status = "locked";
          };
          "security.OCSP.require" = {
            Value = true;
            Status = "locked";
          };
          "security.cert_pinning.enforcement_level" = {
            Value = 2;
            Status = "locked";
          };
          "network.cookie.cookieBehavior" = {
            Value = 2;
            Status = "locked";
          };
          "javascript.enabled" = {
            Value = false;
            Status = "locked";
          };
        };
      };
    };

    profiles.default = {
      isDefault = true;
      settings = {
        # --- Contenu distant / HTML ---
        "mailnews.display.html_as" = 3; # texte brut seul (1 = HTML sanitized si besoin)
        "mailnews.display.prefer_plaintext" = true;
        "mailnews.display.disallow_mime_handlers" = 3;
        "mail.inline_attachments" = false;
        "mailnews.message_display.allow_plugins" = false;
        "mail.showCondensedAddresses" = false; # voir les vraies adresses
        "mail.compose.attach_vcard" = false;

        # --- Anti-tracking / fuite d'infos ---
        "mail.mdn.report.enabled" = false; # pas d'accusés de lecture
        "mail.mdn.report.not_in_to_cc" = 2;
        "mail.mdn.report.outside_domain" = 2;
        "mail.mdn.report.other" = 2;
        "mailnews.headers.sendUserAgent" = false;
        "mail.suppress_content_disposition" = true;
        "network.http.sendRefererHeader" = 0;
        "network.dns.disablePrefetch" = true;
        "network.prefetch-next" = false;
        "network.predictor.enabled" = false;
        "geo.enabled" = false;
        "javascript.options.wasm" = false;

        # --- Télémétrie / services ---
        "toolkit.telemetry.enabled" = false;
        "toolkit.telemetry.unified" = false;
        "datareporting.healthreport.uploadEnabled" = false;
        "datareporting.policy.dataSubmissionEnabled" = false;
        "app.update.auto" = false;
        "mail.chat.enabled" = false;
        "mail.chat.play_sound" = false;
        "mail.rss.enabled" = false;
        "gloda.enabled" = true;
        "mail.provider.enabled" = false; # pas de recherche de comptes en ligne
        "mailnews.auto_config.fetchFromISP.enabled" = false;
        "mailnews.auto_config.fetchFromExchange.enabled" = false;
        "mailnews.auto_config.guess.enabled" = false;
        "mailnews.auto_config_url" = "";
        "mailnews.auto_config.addons_url" = "";
        "mail.collect_email_address_outgoing" = false;
        "mail.shell.checkDefaultClient" = false;
        "extensions.getAddons.cache.enabled" = false;
        "browser.safebrowsing.malware.enabled" = false;
        "browser.safebrowsing.phishing.enabled" = false;
        "browser.safebrowsing.downloads.remote.enabled" = false;

        # --- Chiffrement / TLS ---
        "security.tls.version.min" = 3;
        "security.ssl3.rsa_aes_128_sha" = false;
        "security.ssl3.rsa_aes_256_sha" = false;
        "security.ssl3.ecdhe_rsa_aes_128_sha" = false;
        "security.ssl3.ecdhe_ecdsa_aes_128_sha" = false;
        "mail.server.default.authMethod" = 10; # OAuth2/Kerberos/… ; mettre 3 (mdp chiffré) si pas d'OAuth
        "mail.smtpserver.default.try_ssl" = 3; # STARTTLS/SSL obligatoire
        "mail.server.default.socketType" = 3; # SSL/TLS (mettre 2 pour STARTTLS si requis)

        # --- OpenPGP natif ---
        "mail.openpgp.allow_external_gnupg" = true; # utile avec YubiKey/gpg-agent
        "mail.openpgp.alternative_gpg_path" = "";
        "mail.e2ee.auto_enable" = true;
        "mail.e2ee.auto_disable" = false;
        "mail.e2ee.notify_on_unverified_keys" = true;
        "mail.identity.default.protectSubject" = true; # sujet chiffré
        "mail.identity.default.sign_mail" = true;
        "mail.identity.default.encrypt_mail_by_default" = false; # true si tous tes correspondants ont une clé
        "mail.identity.default.attachPgpKey" = false;

        # --- Divers ---
        "mailnews.start_page.enabled" = false;
        "mail.biff.show_alert" = false; # pas de contenu en notif
        "mail.spam.manualMark" = true;
        "mail.spam.markAsReadOnSpam" = true;
        "mail.server.default.check_new_mail" = true;
      };
    };
  };
}
