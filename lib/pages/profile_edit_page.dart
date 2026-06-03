import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/constants/app_theme.dart';
import '../l10n/app_text.dart';
import '../models/user_model.dart';
import '../providers/user_provider.dart';
import '../utils/avatar_image_provider.dart';
import '../utils/toast_util.dart';

class ProfileEditPage extends StatefulWidget {
  const ProfileEditPage({super.key});

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  late final TextEditingController _nicknameController;
  late final TextEditingController _signatureController;
  late String _avatarUrl;
  bool _avatarChanged = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<UserProvider>().user;
    _nicknameController = TextEditingController(
      text: user == null ? '' : user.displayName,
    );
    _signatureController = TextEditingController(text: user?.signature ?? '');
    _avatarUrl = user?.avatarUrl ?? '';
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _signatureController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final nickname = _nicknameController.text.trim();
    final signature = _signatureController.text.trim();
    if (nickname.isEmpty) {
      ToastUtil.show(AppText.cached('nicknameRequired'));
      return;
    }
    final userProvider = context.read<UserProvider>();
    final gender = userProvider.user?.gender ?? 0;
    final avatarUrl = await _persistPickedAvatar();
    if (!mounted) {
      return;
    }
    await userProvider.updateLocalProfile(
      nickname: nickname,
      signature: signature,
      gender: gender,
      avatarUrl: avatarUrl,
    );
    if (!mounted) {
      return;
    }
    ToastUtil.show(AppText.cached('profileSaved'));
    AppRoutes.back(context);
  }

  Future<void> _pickAvatar() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 82,
      );
      if (image == null || !mounted) {
        return;
      }
      setState(() {
        _avatarUrl = image.path;
        _avatarChanged = true;
      });
    } catch (_) {
      ToastUtil.show(AppText.cached('albumPermissionFailed'));
    }
  }

  Future<String> _persistPickedAvatar() async {
    if (!_avatarChanged || _avatarUrl.isEmpty) {
      return _avatarUrl;
    }
    final source = File(_avatarUrl);
    if (!source.existsSync()) {
      return _avatarUrl;
    }
    final directory = await getApplicationDocumentsDirectory();
    final extension = _fileExtension(source.path);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final saved = File(
      '${directory.path}${Platform.pathSeparator}profile_avatar_$timestamp$extension',
    );
    await source.copy(saved.path);
    return saved.path;
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppTheme.pageGradient),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 10, 6),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: context.t('back'),
                      onPressed: () => AppRoutes.back(context),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          context.t('profileEdit'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _save,
                      style: TextButton.styleFrom(
                        foregroundColor: AppTheme.brandGold,
                        minimumSize: const Size(48, 40),
                        padding: EdgeInsets.zero,
                      ),
                      child: Text(
                        context.t('save'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final topPadding = (constraints.maxHeight * 0.15).clamp(
                      44.0,
                      112.0,
                    );
                    return SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(16, topPadding, 16, 44),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Center(
                                child: _AvatarEditor(
                                  avatarUrl: _avatarUrl,
                                  onTap: _pickAvatar,
                                ),
                              ),
                              const SizedBox(height: 30),
                              _EditGroup(
                                children: [
                                  _EditTextRow(
                                    label: context.t('nickname'),
                                    controller: _nicknameController,
                                    hintText: context.t('nicknameHint'),
                                    maxLength: 10,
                                    maxLines: 1,
                                  ),
                                  _EditTextRow(
                                    label: context.t('signature'),
                                    controller: _signatureController,
                                    hintText: context.t('signatureHint'),
                                    maxLength: 20,
                                    minLines: 1,
                                    maxLines: 3,
                                  ),
                                  _ReadonlyInfoRow(
                                    label: context.t('account'),
                                    value: _accountText(context, user),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 22),
                              Text(
                                context.t('profileNote'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppTheme.textDim,
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _fileExtension(String path) {
  final dotIndex = path.lastIndexOf('.');
  if (dotIndex < 0 || dotIndex == path.length - 1) {
    return '.jpg';
  }
  return path.substring(dotIndex);
}

String _accountText(BuildContext context, UserModel? user) {
  if (user == null) {
    return context.t('notLoggedIn');
  }
  if (user.username.isNotEmpty) {
    return user.username;
  }
  if (user.email.isNotEmpty) {
    return user.email;
  }
  if (user.emailMasked.isNotEmpty) {
    return user.emailMasked;
  }
  return user.mobileMasked.isNotEmpty ? user.mobileMasked : context.t('notBound');
}

class _AvatarEditor extends StatelessWidget {
  const _AvatarEditor({required this.avatarUrl, required this.onTap});

  final String avatarUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final avatarProvider = avatarImageProvider(avatarUrl, cacheSize: 320);
    return ExcludeFocus(
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            SizedBox(
              width: 92,
              height: 92,
              child: CircleAvatar(
                backgroundColor: const Color(0xFF321015),
                foregroundImage: avatarProvider,
                child: const Icon(Icons.person, color: Colors.white, size: 44),
              ),
            ),
            Positioned(
              right: -2,
              bottom: 4,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: const Color(0xFF4B3932),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.photo_camera,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditGroup extends StatelessWidget {
  const _EditGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2A090D).withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: children),
    );
  }
}

class _ReadonlyInfoRow extends StatelessWidget {
  const _ReadonlyInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      child: Row(
        children: [
          SizedBox(
            width: 62,
            height: 24,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                label,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 15,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                height: 1.2,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.lock_outline, color: AppTheme.textDim, size: 16),
        ],
      ),
    );
  }
}

class _EditTextRow extends StatefulWidget {
  const _EditTextRow({
    required this.label,
    required this.controller,
    required this.hintText,
    required this.maxLength,
    this.minLines,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final String hintText;
  final int maxLength;
  final int? minLines;
  final int maxLines;

  @override
  State<_EditTextRow> createState() => _EditTextRowState();
}

class _EditTextRowState extends State<_EditTextRow> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_refreshCounter);
  }

  @override
  void didUpdateWidget(covariant _EditTextRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_refreshCounter);
      widget.controller.addListener(_refreshCounter);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_refreshCounter);
    super.dispose();
  }

  void _refreshCounter() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMultiline = widget.maxLines > 1;
    return Container(
      constraints: BoxConstraints(minHeight: isMultiline ? 82 : 58),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
        ),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 44),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 62,
                  height: 24,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      widget.label,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 15,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    maxLength: widget.maxLength,
                    minLines: widget.minLines,
                    maxLines: widget.maxLines,
                    textAlign: TextAlign.left,
                    keyboardType: isMultiline
                        ? TextInputType.multiline
                        : TextInputType.text,
                    textInputAction: isMultiline
                        ? TextInputAction.newline
                        : TextInputAction.done,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(widget.maxLength),
                    ],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      hintText: widget.hintText,
                      hintStyle: const TextStyle(
                        color: AppTheme.textDim,
                        fontWeight: FontWeight.w700,
                      ),
                      counterText: '',
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Text(
              '${widget.controller.text.characters.length}/${widget.maxLength}',
              style: const TextStyle(
                color: AppTheme.textDim,
                fontSize: 11,
                height: 1,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
