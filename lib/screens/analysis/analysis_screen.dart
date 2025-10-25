import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:go_router/go_router.dart';
import 'package:hire_iq/models/resume_submission.dart';
import 'package:hire_iq/services/resume_analysis_service.dart';
import 'package:hire_iq/services/resume_extractor_service.dart';
import 'package:hire_iq/utils/app_theme.dart';
import 'package:hire_iq/widgets/analysis_screen/resume_upload.dart';
import 'package:hire_iq/widgets/shared/app_bottom_navigation.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  final _fireStore = FirebaseFirestore.instance;
  final _formKey = GlobalKey<FormState>();
  final _jobTitleController = TextEditingController();
  final _jobDescController = TextEditingController();
  final activeUser = FirebaseAuth.instance.currentUser;
  PlatformFile? resumeFile;
  bool _isAnalyzing = false;
  String? fileError;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.go('/analysis/1');
    });
    super.initState();
  }

  @override
  void dispose() {
    _jobTitleController.dispose();
    _jobDescController.dispose();
    super.dispose();
  }

  void _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ["jpg", "pdf", "doc", "docx", "png"],
      withData: true,
    );
    if (result != null) {
      setState(() {
        resumeFile = result.files.single;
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
    if (_formKey.currentState != null) {
      _formKey.currentState!.reset();
    }
    setState(() {
      resumeFile = null;
      fileError = null;
    });
  }

  void _analyzeResume() async {
    if (resumeFile == null) {
      setState(() {
        fileError = "Please select a file";
      });
    }

    if (_formKey.currentState!.validate() && resumeFile != null) {
      try {
        setState(() {
          _isAnalyzing = true;
        });
        debugPrint(
          "Job title: ${_jobTitleController.text}\n"
          "Job description: ${_jobDescController.text}\n"
          "Resume: ${resumeFile?.name}",
        );

        final re = ResumeExtractorService();
        final extractedText = await re.extractText(resumeFile!);

        final resumeAnalysisService = ResumeAnalysisService();

        final docRef = _fireStore.collection("resumeSubmissions").doc();
        final id = docRef.id;

        final resumeSubmission = ResumeSubmission(
          id: id,
          userId: _fireStore.doc("users/${activeUser!.uid}"),
          jobTitle: _jobTitleController.text,
          jobDescription: _jobDescController.text,
          resumeText: extractedText,
          createdAt: DateTime.now(),
        );
        await resumeAnalysisService.insertResumeSubmission(resumeSubmission);
        context.go("/analysis/$id");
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
                    ResumeUpload(
                      resumeFile: resumeFile,
                      onPickFile: _pickFile,
                      onRemoveFile: _removeFile,
                      fileError: fileError,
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
                                "Analyze Resume",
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
