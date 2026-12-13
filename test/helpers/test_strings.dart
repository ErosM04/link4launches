import 'package:link4launches/core/localization/string_resources.dart';

/// Minimal text resources used by unit tests.
const testStrings = StringResources({
  'error_for_launch': '{error} for {name}',
  'error_cannot_save_data': 'Cannot save launch data',
  'error_unable_load_launches': 'Unable to load new launches',
  'error_unexpected': 'An unexpected error occurred',
  'error_looking_for_launches':
      'An error occurred while looking for new launches',
  'error_free_requests_exhausted': 'Error 429 : free request exhausted',
  'error_unexpected_api_response': 'Unexpected response from the launch API',
  'error_with_code': 'Error {code} : {detail}',
  'error_due_to': 'due to {reason}',
  'error_unknown': 'Unknown error',
  'update_install_failed_message': 'The update could not be installed: {error}',
  'update_download_failed_message': 'The update download failed: {error}',
  'update_check_failed': 'Unable to check for updates.',
  'update_check_failed_with_code':
      'Unable to check for updates (error {code}).',
});
