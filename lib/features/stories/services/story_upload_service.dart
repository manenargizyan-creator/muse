import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class StoryUploadService {
  final ImagePicker _imagePicker;
  final FirebaseStorage _storage;
  final FirebaseAuth _auth;

  StoryUploadService({
    ImagePicker? imagePicker,
    FirebaseStorage? storage,
    FirebaseAuth? auth,
  }) : _imagePicker = imagePicker ?? ImagePicker(),
       _storage = storage ?? FirebaseStorage.instance,
       _auth = auth ?? FirebaseAuth.instance;

  Future<XFile?> pickImage() async {
    return _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
    );
  }

  Future<String> uploadStoryImage(XFile image) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Նախ պետք է մուտք գործել հաշիվ։');
    }

    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';

    final reference = _storage
        .ref()
        .child('stories')
        .child(user.uid)
        .child(fileName);

    final uploadTask = await reference.putData(
      await image.readAsBytes(),
      SettableMetadata(contentType: 'image/jpeg'),
    );

    return uploadTask.ref.getDownloadURL();
  }

  Future<void> deleteStoryImage(String imageUrl) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Նախ պետք է մուտք գործել հաշիվ։');
    }

    final reference = _storage.refFromURL(imageUrl);
    final path = reference.fullPath;
    final expectedPrefix = 'stories/${user.uid}/';

    if (!path.startsWith(expectedPrefix)) {
      throw Exception('Դու չես կարող ջնջել ուրիշի նկարը։');
    }

    await reference.delete();
  }
}
