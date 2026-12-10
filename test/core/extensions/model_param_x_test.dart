import 'package:bsda_cli/core/extensions/model_param_x.dart';
import 'package:bsda_cli/domain/params/model_param.dart';
import 'package:test/test.dart';

void main() {
  group('ModelParamX', () {
    test(''
        'Given a ModelParam, '
        'When modelPath is accessed, '
        'Then returns model file path inside feature models directory'
        '', () {
      const model = ModelParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
        versionName: 'v1',
        featureName: 'note',
        modelName: 'note_create_request',
        props: [],
      );

      expect(
        model.modelPath,
        equals(
          '/tmp/delux_pos/lib/src/v1/note/models/note_create_request.dart',
        ),
      );
    });
  });
}
