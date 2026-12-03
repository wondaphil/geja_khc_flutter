
import 'package:dio/dio.dart';

class ApiErrorMessage {
  static String from(Object error) {
    if (error is DioException) {
      final statusCode = error.response?.statusCode;

      // HTTP errors: the server responded.
      if (statusCode != null) {
        switch (statusCode) {
          case 400:
            return '⚠️ የተላከው ጥያቄ ትክክል አይደለም።\n'
                'እባክዎ ያስገቡትን መረጃ ያረጋግጡ።';

          case 401:
            return '⚠️ የመግቢያ ፈቃድዎ ጊዜ አልፏል ወይም ተቀባይነት የለውም።\n'
                'እባክዎ እንደገና ይግቡ።';

          case 403:
            return '⚠️ ይህን መረጃ ለማየት ወይም ለማስተካከል ፈቃድ የለዎትም።';

          case 404:
            return '⚠️ የተጠየቀው መረጃ ወይም የአገልግሎት አድራሻ አልተገኘም።';

          case 405:
            return '⚠️ ይህ የጥያቄ ዓይነት በሰርቨሩ አይፈቀድም።';

          case 408:
            return '⚠️ የጥያቄው ጊዜ አልፏል።\n'
                'እባክዎ እንደገና ይሞክሩ።';

          case 429:
            return '⚠️ በአጭር ጊዜ ብዙ ጥያቄዎች ተልከዋል።\n'
                'እባክዎ ትንሽ ቆይተው ይሞክሩ።';

          default:
            if (statusCode >= 500) {
              return '⚠️ በሰርቨሩ ውስጥ ችግር ተፈጥሯል።\n'
                  'HTTP Error: $statusCode\n'
                  'እባክዎ በኋላ እንደገና ይሞክሩ።';
            }

            return '⚠️ ጥያቄው አልተሳካም።\n'
                'HTTP Error: $statusCode';
        }
      }

      // No HTTP response: connection or transport problem.
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
          return '⚠️ ከሰርቨሩ ጋር ለመገናኘት የተመደበው ጊዜ አልፏል።';

        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return '⚠️ ከሰርቨሩ ምላሽ ለማግኘት የተመደበው ጊዜ አልፏል።\n'
              'እባክዎ እንደገና ይሞክሩ።';

        case DioExceptionType.connectionError:
          return '⚠️ ከሰርቨሩ ጋር መገናኘት አልተቻለም።\n'
              'እባክዎ የኢንተርኔት ግንኙነትዎንና የሰርቨር አድራሻውን ያረጋግጡ።';

        case DioExceptionType.badCertificate:
          return '⚠️ የሰርቨሩ የደህንነት ሰርተፊኬት (SSL) ችግር አለበት።\n'
              'እባክዎ እርዳታ ይጠይቁ።';

        case DioExceptionType.cancel:
          return 'ጥያቄው ተሰርዟል።';

        default:
          return '⚠️ የግንኙነት ችግር ተፈጥሯል።\n'
              'እባክዎ እንደገና ይሞክሩ።';
      }
    }

    // Non-Dio errors: parsing, casting, unexpected app errors.
    return '⚠️ ያልተጠበቀ ችግር ተፈጥሯል።\n'
              'እባክዎ እንደገና ይሞክሩ።';
  }
}
