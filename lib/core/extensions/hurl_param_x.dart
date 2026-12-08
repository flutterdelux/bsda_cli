import 'package:path/path.dart' as p;

import '../../domain/params/hurl_param.dart';
import 'backend_param_x.dart';

extension HurlParamX on HurlParam {
  String get versionHurlPath => p.join(hurlPath, versionName);
  String get featureHurlPath => p.join(versionHurlPath, '$featureName.hurl');

  String get targetHurlPath {
    if (versionName != null && featureName != null) return featureHurlPath;
    if (versionName != null) return versionHurlPath;
    return hurlPath;
  }
}
