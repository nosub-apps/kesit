import '../../l10n/gen/app_localizations.dart';
import '../domain/update_controller.dart';

String updateErrorMessage(AppLocalizations t, UpdateError error) =>
    switch (error) {
      UpdateError.checkFailed => t.updateCheckFailed,
      UpdateError.downloadFailed => t.updateDownloadFailed,
      UpdateError.checksumMismatch => t.updateChecksumFailed,
      UpdateError.installFailed => t.updateInstallFailed,
      UpdateError.pageFailed => t.updatePageFailed,
    };
