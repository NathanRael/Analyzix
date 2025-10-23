import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:hire_iq/services/auth_service.dart';
import 'package:hire_iq/utils/app_theme.dart';
import 'package:hire_iq/widgets/shared/app_bottom_navigation.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  final _authService = AuthService();

  final _formKey = GlobalKey<FormState>();
  final _jobTitleController = TextEditingController();
  final _jobDescController = TextEditingController();
  final _yearsOfExpController = TextEditingController();
  PlatformFile? resumeFile;
  bool _isAnalyzing = false;

  @override
  void dispose() {
    _jobTitleController.dispose();
    _jobDescController.dispose();
    _yearsOfExpController.dispose();
    super.dispose();
  }

  void _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ["jpg", "pdf", "doc", "docx", "png"],
    );
    if (result != null) {
      setState(() {
        resumeFile = result.files.first;
      });
    } else {}
  }

  void _removeFile() {
    setState(() {
      resumeFile = null;
    });
  }

  void _clearForm() {
    _jobDescController.clear();
    _jobTitleController.clear();
    _yearsOfExpController.clear();
    if (_formKey.currentState != null) {
      _formKey.currentState!.reset();
    }
    setState(() {
      resumeFile = null;
    });
  }

  void _analyzeResume() async {
    if (_formKey.currentState!.validate()) {
      try {
        setState(() {
          _isAnalyzing = true;
        });
        debugPrint(
          "Job title: ${_jobTitleController.text}\n"
          "Job description: ${_jobDescController.text}\n"
          "Years of experience: ${_yearsOfExpController.text}\n"
          "Resume: ${resumeFile?.name}",
        );

        _clearForm();
      } finally {
        setState(() {
          _isAnalyzing = false;
        });
      }
    }
  }

  Widget _jobTitleBuilder() {
    final List<String> suggestions = [
      "Software Engineer",
      "Frontend developer",
      "Backend developer",
      "Data Scientist",
      "AI Engineer",
    ];
    return TypeAheadField<String>(
      itemBuilder: (context, String suggestion) {
        return ListTile(title: Text(suggestion));
      },
      onSelected: (String suggestion) {
        _jobTitleController.text = suggestion;
      },
      controller: _jobTitleController,
      suggestionsCallback: (pattern) {
        return suggestions
            .where(
              (suggestion) =>
                  suggestion.toLowerCase().contains(pattern.toLowerCase()),
            )
            .toList();
      },
      builder: (context, controller, focusNode) => TextFormField(
        controller: controller,
        focusNode: focusNode,
        autofocus: false,
        decoration: InputDecoration(
          hintText: "Which job do you want to apply for ?",
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter a job title';
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          spacing: 12,
          children: [
            Container(
              margin: EdgeInsets.only(left: 12),
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.primary.withValues(alpha: 0.6),
                  ],
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: Icon(Iconsax.scan, color: Colors.white)),
            ),
            Column(
              spacing: 4,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Analysis",
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
                ),
                Text(
                  "Analyze your resume according to a job",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(12),
          child: Container(
            color: Colors.black.withValues(alpha: 0.1),
            height: 1.0,
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              spacing: 16,
              children: [
                SizedBox(height: 32),
                Column(
                  spacing: 16,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text(
                          "Job title",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        _jobTitleBuilder(),
                      ],
                    ),
                    Column(
                      spacing: 4,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Job description",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        TextFormField(
                          controller: _jobDescController,
                          keyboardType: TextInputType.multiline,
                          minLines: 3,
                          maxLines: null,
                          decoration: InputDecoration(
                            hintText: "Paste the job description here",
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter a job description';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text(
                          "Years of experience",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        TextFormField(
                          controller: _yearsOfExpController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(
                            hintText: "Your years of experience",
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your years of experience';
                            }
                            if (int.tryParse(value) == null) {
                              return 'Please enter a valid number';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text(
                          "Resume",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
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
                            if (resumeFile != null)
                              Positioned(
                                right: 0,
                                top: 0,
                                child: IconButton(
                                  onPressed: _removeFile,
                                  icon: Icon(LucideIcons.x, size: 20),
                                  style: ButtonStyle(
                                    shape: WidgetStatePropertyAll(
                                      RoundedRectangleBorder(
                                        side: BorderSide(
                                          color: Colors.black45.withOpacity(
                                            0.2,
                                          ),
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
                                  if (resumeFile == null)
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
                                            onPressed: _pickFile,
                                            style: ButtonStyle(
                                              maximumSize:
                                                  WidgetStatePropertyAll(
                                                    Size(double.infinity, 40),
                                                  ),
                                              backgroundColor:
                                                  WidgetStatePropertyAll(
                                                    Theme.of(
                                                      context,
                                                    ).colorScheme.secondary,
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
                                  if (resumeFile != null)
                                    Center(
                                      child: Column(
                                        spacing: 12,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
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
                                            "${(resumeFile!.size / (1024 * 1024)).toStringAsFixed(2)} MB",
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: _analyzeResume,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Theme.of(context).colorScheme.primary,
                          Theme.of(context).colorScheme.secondary,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    height: 48,
                    child: _isAnalyzing
                        ? Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Analyze resume",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              SizedBox(width: 12),
                              Icon(
                                Iconsax.flash,
                                size: 24,
                                color: Colors.white,
                              ),
                            ],
                          ),
                  ),
                ),
                SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
