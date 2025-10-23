import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart' show SvgPicture;

import 'package:hire_iq/utils/app_theme.dart' show AppColors;
import 'package:lucide_icons_flutter/lucide_icons.dart' show LucideIcons;

// typedef FileChangeCallback = void Function(PlatformFile? file);
typedef FilePickerCallback = void Function();

class ResumeUpload extends StatefulWidget {
  final PlatformFile? resumeFile;
  final FilePickerCallback onPickFile;
  final FilePickerCallback onRemoveFile;
  final String? fileError;

  const ResumeUpload({
    super.key,
    required this.resumeFile,
    required this.onPickFile,
    required this.onRemoveFile,
    this.fileError,
  });

  @override
  State<ResumeUpload> createState() => _ResumeUploadState();
}

class _ResumeUploadState extends State<ResumeUpload> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    PlatformFile? resumeFile = widget.resumeFile;
    final bool hasFile = widget.resumeFile != null;
    final bool hasError =
        widget.fileError != null && widget.fileError!.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          "Resume",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        Stack(
          children: [
            Container(
              width: double.infinity,
              height: 240,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.secondary.withOpacity(0.4),
                  width: 1,
                ),
              ),
            ),
            if (hasFile)
              Positioned(
                right: 0,
                top: 0,
                child: IconButton(
                  onPressed: widget.onRemoveFile,
                  icon: Icon(LucideIcons.x, size: 20),
                  style: ButtonStyle(
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        side: BorderSide(
                          color: Colors.black45.withOpacity(0.2),
                        ),
                        borderRadius: BorderRadius.circular(54),
                      ),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Column(
                children: [
                  if (!hasFile)
                    Center(
                      child: Column(
                        spacing: 8,
                        children: [
                          Image.asset(
                            "assets/images/resume.png",
                            width: 86,
                            height: 86,
                            fit: BoxFit.cover,
                          ),
                          Column(
                            children: [
                              Text(
                                "Upload your resume",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text("(PDF, DOCX, TXT) "),
                            ],
                          ),
                          FilledButton(
                            onPressed: widget.onPickFile,
                            style: ButtonStyle(
                              maximumSize: WidgetStatePropertyAll(
                                Size(double.infinity, 40),
                              ),
                              backgroundColor: WidgetStatePropertyAll(
                                Theme.of(context).colorScheme.secondary,
                              ),
                            ),
                            child: Text(
                              "Select file",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (hasFile)
                    Center(
                      child: Column(
                        spacing: 12,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            "assets/icons/pdf-file.svg",
                            width: 48,
                            height: 48,
                          ),
                          Text(
                            resumeFile!.name,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            "${(resumeFile.size / (1024 * 1024)).toStringAsFixed(2)} MB",
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Text(
              widget.fileError!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
