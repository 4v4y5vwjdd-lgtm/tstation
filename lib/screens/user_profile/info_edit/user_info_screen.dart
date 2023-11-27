import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import 'package:email_validator/email_validator.dart';
import 'package:flutter_exif_rotation/flutter_exif_rotation.dart';
import 'package:get_it/get_it.dart';
import 'package:hl_image_picker/hl_image_picker.dart';
import 'package:intl/intl.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:path_provider/path_provider.dart';

import '../../../config/definition.dart';
import '../../../enums/account_settings.dart';
import '../../../l10n/l10n.dart';
import '../../../models/user.dart';
import '../../../services/api.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/dialog.dart';
import '../../../utils/exception.dart';
import '../../../utils/fileio.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';
import 'package:path/path.dart' as path;
import 'title_change_screen.dart';
import 'widget/text_field_edit_screen.dart';

GetIt _getIt = GetIt.instance;

class UserInfoScreen extends StatefulWidget {
  const UserInfoScreen({
    super.key,
    required this.passedInAvatar,
  });
  final File passedInAvatar;

  @override
  State<UserInfoScreen> createState() => _UserInfoScreenState();
}

class _UserInfoScreenState extends State<UserInfoScreen> {
  File? _image;
  final _picker = HLImagePicker();
  Map<String, dynamic>? errorMsg;

  void _openPicker() async {
    final images = await _picker.openPicker(
      pickerOptions: HLPickerOptions(
        maxSelectedAssets: 1,
        mediaType: MediaType.image,
        enablePreview: true,
      ),
      localized: LocalizedImagePicker(
        doneText: L10n.of(context)!.confirm,
        maxSelectedAssetsErrorText: L10n.of(context)!.maxPhoto(1),
        okText: 'OK',
        defaultAlbumName: L10n.of(context)!.recent,
      ),
    );

    // Fix orientation
    Directory tempDir = await getTemporaryDirectory();
    String filename = DateTime.timestamp().toString();
    String extension = path.extension(images[0].path).substring(1);
    File imageCopied = File('${tempDir.absolute.path}/$filename.$extension');
    imageCopied.writeAsBytesSync(File(images[0].path).readAsBytesSync());
    File finalImg = await FlutterExifRotation.rotateAndSaveImage(path: imageCopied.path);
    if (context.mounted) context.loaderOverlay.show();
    try {
      var res = await Api().put(
        path: '/api/user',
        payload: {
          'photo': base64Encode(finalImg.readAsBytesSync()),
        },
        headers: Api().defaultHeaders,
      );

      if (!(res?.success ?? false)) {
        setState(() {
          errorMsg = formatErrorMap(res?.validationErrors());
        });
      } else {
        await user.fetchUserData();
        var image = await networkImageToTempFile(
          user.avatar,
          user.avatarFileName,
        );
        setState(() {});
        if (context.mounted) {
          AppToast.success(L10n.of(context)!.userProfUpdated);
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => UserInfoScreen(
                passedInAvatar: image,
              ),
            ),
          );
        }
      }
    } on InternetConnectionException catch (_) {
      if (context.mounted) {
        showNoInternetDialog(context: context);
      }
    } finally {
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
    }
  }

  final User user = _getIt.get<User>();
  @override
  void initState() {
    _image = widget.passedInAvatar;
    setState(() {});

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          L10n.of(context)!.accSettings,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Avatar
                    GestureDetector(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(22, 15, 0, 0),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: MediaQuery.of(context).size.width * 0.15,
                              backgroundImage: FileImage(_image!),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(0, 95, 0, 0),
                              child: Icon(
                                Icons.edit,
                                size: 18,
                                color: AppColor.theme,
                              ),
                            ),
                          ],
                        ),
                      ),
                      onTap: () async {
                        _openPicker();
                      },
                    ),
                  ],
                ),
                const SizedBox(
                  height: 35,
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => TextFieldEditScreen(
                          fieldType: AccountSettings.username,
                          initialValue: user.username,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return L10n.of(context)!.required;
                            }
                            if (value.length < 5) {
                              return L10n.of(context)!.username5Char;
                            }
                            if (value.length > 10) {
                              return L10n.of(context)!.username10Char;
                            }
                            if (value.contains(RegExp(r'\s'))) {
                              return L10n.of(context)!.usernameNoSpace;
                            }
                            if (value.contains(
                              RegExp(
                                  r'(\u00a9|\u00ae|[\u2000-\u3300]|\ud83c[\ud000-\udfff]|\ud83d[\ud000-\udfff]|\ud83e[\ud000-\udfff])'),
                            )) {
                              return L10n.of(context)!.usernameNoEmoji;
                            }
                            return null;
                          },
                        ),
                      ),
                    );
                  },
                  child: Container(
                    color: Colors.transparent,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              L10n.of(context)!.username,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  user.username,
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontWeight: FontWeight.w400,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(
                                  width: 3,
                                ),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  color: AppColor.paragraph,
                                  size: 16,
                                ),
                              ],
                            )
                          ],
                        ),
                        Divider(
                          color: AppColor.paragraph,
                          height: 40,
                        )
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => TextFieldEditScreen(
                          fieldType: AccountSettings.dob,
                          initialValue: DateFormat('yyyy-MM-dd').format(DateTime.parse(user.dob)).toString(),
                        ),
                      ),
                    );
                  },
                  child: Container(
                    color: Colors.transparent,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              L10n.of(context)!.birth,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  DateFormat('yyyy-MM-dd').format(DateTime.parse(user.dob)).toString(),
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontWeight: FontWeight.w400,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(
                                  width: 3,
                                ),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  color: AppColor.paragraph,
                                  size: 16,
                                ),
                              ],
                            )
                          ],
                        ),
                        Divider(
                          color: AppColor.paragraph,
                          height: 40,
                        )
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => TitleChangeScreen(
                          initialValue: user.title?.id == 1,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    color: Colors.transparent,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              L10n.of(context)!.userTitle,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  user.title!.name.get(AppLocalization.currentLocale!),
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontWeight: FontWeight.w400,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(
                                  width: 3,
                                ),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  color: AppColor.paragraph,
                                  size: 16,
                                ),
                              ],
                            )
                          ],
                        ),
                        Divider(
                          color: AppColor.paragraph,
                          height: 40,
                        )
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => TextFieldEditScreen(
                          fieldType: AccountSettings.firstname,
                          initialValue: user.firstname,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    color: Colors.transparent,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              L10n.of(context)!.firstname,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  user.firstname ?? '',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontWeight: FontWeight.w400,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(
                                  width: 3,
                                ),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  color: AppColor.paragraph,
                                  size: 16,
                                ),
                              ],
                            )
                          ],
                        ),
                        Divider(
                          color: AppColor.paragraph,
                          height: 40,
                        )
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => TextFieldEditScreen(
                          fieldType: AccountSettings.lastname,
                          initialValue: user.lastname,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    color: Colors.transparent,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              L10n.of(context)!.lastname,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  user.lastname ?? '',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontWeight: FontWeight.w400,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(
                                  width: 3,
                                ),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  color: AppColor.paragraph,
                                  size: 16,
                                ),
                              ],
                            )
                          ],
                        ),
                        Divider(
                          color: AppColor.paragraph,
                          height: 40,
                        )
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => TextFieldEditScreen(
                          fieldType: AccountSettings.email,
                          initialValue: user.email,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return L10n.of(context)!.required;
                            }
                            if (!EmailValidator.validate(value)) {
                              return L10n.of(context)!.validEmail;
                            }
                            return null;
                          },
                        ),
                      ),
                    );
                  },
                  child: Container(
                    color: Colors.transparent,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              L10n.of(context)!.email,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  user.email ?? '',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontWeight: FontWeight.w400,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(
                                  width: 3,
                                ),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  color: AppColor.paragraph,
                                  size: 16,
                                ),
                              ],
                            )
                          ],
                        ),
                        Divider(
                          color: AppColor.paragraph,
                          height: 40,
                        )
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => TextFieldEditScreen(
                          fieldType: AccountSettings.description,
                          initialValue: user.description,
                          validator: (String? value) => null,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    color: Colors.transparent,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              L10n.of(context)!.des,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: AppColor.paragraph,
                              size: 16,
                            )
                          ],
                        ),
                        Divider(
                          color: AppColor.paragraph,
                          height: 40,
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
