import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/constants/app_theme.dart';
import '../models/user_model.dart';
import '../providers/user_provider.dart';
import '../utils/toast_util.dart';

class ProfileEditPage extends StatefulWidget {
  const ProfileEditPage({super.key});

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  late final TextEditingController _nicknameController;
  late final TextEditingController _signatureController;
  late int _gender;

  @override
  void initState() {
    super.initState();
    final user = context.read<UserProvider>().user;
    _nicknameController = TextEditingController(
      text: user?.displayName == '未登录用户' ? '' : user?.displayName ?? '',
    );
    _signatureController = TextEditingController(text: user?.signature ?? '');
    _gender = user?.gender ?? 0;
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
      ToastUtil.show('请输入昵称');
      return;
    }
    await context.read<UserProvider>().updateLocalProfile(
      nickname: nickname,
      signature: signature,
      gender: _gender,
    );
    if (!mounted) {
      return;
    }
    ToastUtil.show('资料已保存');
    AppRoutes.back(context);
  }

  Future<void> _selectGender() async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: const Color(0xFF2A090D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '选择性别',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              _GenderOption(
                label: '男',
                selected: _gender == 1,
                onTap: () => Navigator.of(context).pop(1),
              ),
              _GenderOption(
                label: '女',
                selected: _gender == 2,
                onTap: () => Navigator.of(context).pop(2),
              ),
              _GenderOption(
                label: '保密',
                selected: _gender == 0,
                onTap: () => Navigator.of(context).pop(0),
              ),
            ],
          ),
        ),
      ),
    );
    if (selected != null && mounted) {
      setState(() => _gender = selected);
    }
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
                      tooltip: '返回',
                      onPressed: () => AppRoutes.back(context),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const Expanded(
                      child: Center(
                        child: Text(
                          '个人信息编辑',
                          style: TextStyle(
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
                      child: const Text(
                        '保存',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                  children: [
                    Center(child: _AvatarEditor(user: user)),
                    const SizedBox(height: 28),
                    _EditGroup(
                      children: [
                        _EditTextRow(
                          label: '昵称',
                          controller: _nicknameController,
                          hintText: '请输入昵称',
                          maxLength: 16,
                        ),
                        _EditTextRow(
                          label: '签名',
                          controller: _signatureController,
                          hintText: '介绍一下自己吧',
                          maxLength: 30,
                        ),
                        _EditActionRow(
                          label: '性别',
                          value: _genderText(_gender),
                          placeholder: '选择性别',
                          onTap: _selectGender,
                        ),
                        _EditActionRow(
                          label: '背景图',
                          value: user?.backgroundImageUrl.isNotEmpty == true
                              ? '已设置'
                              : '',
                          placeholder: '未设置',
                          onTap: () => ToastUtil.show('背景图暂未开放'),
                          showDivider: false,
                        ),
                      ],
                    ),
                    const SizedBox(height: 134),
                    const Text(
                      '个人信息不用于个性化推荐，仅丰富主页内容',
                      style: TextStyle(
                        color: AppTheme.textDim,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _genderText(int gender) {
  return switch (gender) {
    1 => '男',
    2 => '女',
    _ => '',
  };
}

class _AvatarEditor extends StatelessWidget {
  const _AvatarEditor({required this.user});

  final UserModel? user;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 86,
          height: 86,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppTheme.flameGradient,
            border: Border.all(color: AppTheme.brandGold, width: 1.6),
            boxShadow: [
              BoxShadow(
                color: AppTheme.brandRed.withValues(alpha: 0.28),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: CircleAvatar(
            radius: 40,
            backgroundColor: const Color(0xFF321015),
            backgroundImage: user?.avatarUrl.isNotEmpty == true
                ? NetworkImage(user!.avatarUrl)
                : null,
            child: user?.avatarUrl.isNotEmpty == true
                ? null
                : const Icon(Icons.person, color: Colors.white, size: 44),
          ),
        ),
        Positioned(
          right: -2,
          bottom: 4,
          child: GestureDetector(
            onTap: () => ToastUtil.show('头像上传暂未开放'),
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
        ),
      ],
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
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.brandRed.withValues(alpha: 0.18)),
      ),
      child: Column(children: children),
    );
  }
}

class _EditTextRow extends StatelessWidget {
  const _EditTextRow({
    required this.label,
    required this.controller,
    required this.hintText,
    required this.maxLength,
  });

  final String label;
  final TextEditingController controller;
  final String hintText;
  final int maxLength;

  @override
  Widget build(BuildContext context) {
    return _EditRowShell(
      label: label,
      showDivider: true,
      child: TextField(
        controller: controller,
        maxLength: maxLength,
        textAlign: TextAlign.left,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w800,
        ),
        decoration: InputDecoration(
          isDense: true,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          hintText: hintText,
          hintStyle: const TextStyle(
            color: AppTheme.textDim,
            fontWeight: FontWeight.w700,
          ),
          counterText: '',
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

class _EditActionRow extends StatelessWidget {
  const _EditActionRow({
    required this.label,
    required this.value,
    required this.placeholder,
    required this.onTap,
    this.showDivider = true,
  });

  final String label;
  final String value;
  final String placeholder;
  final VoidCallback onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return _EditRowShell(
      label: label,
      showDivider: showDivider,
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Expanded(
              child: Text(
                value.isNotEmpty ? value : placeholder,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: value.isNotEmpty ? Colors.white : AppTheme.textDim,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppTheme.textSecondary,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

class _EditRowShell extends StatelessWidget {
  const _EditRowShell({
    required this.label,
    required this.child,
    required this.showDivider,
  });

  final String label;
  final Widget child;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.only(left: 12),
      decoration: BoxDecoration(
        border: showDivider
            ? Border(
                bottom: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
              )
            : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 78,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _GenderOption extends StatelessWidget {
  const _GenderOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      title: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
      ),
      trailing: selected
          ? const Icon(Icons.check_rounded, color: AppTheme.brandGold)
          : null,
    );
  }
}
