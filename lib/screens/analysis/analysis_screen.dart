import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:hire_iq/constants/job_title.dart';
import 'package:hire_iq/models/resume_submission.dart';
import 'package:hire_iq/providers/resume_submission_provider.dart';
import 'package:hire_iq/services/ai/ai_service.dart';
import 'package:hire_iq/services/ai/ai_http_service.dart';
import 'package:hire_iq/services/file_service.dart';
import 'package:hire_iq/services/resume_extractor_service.dart'
    show ResumeExtractorService;
import 'package:hire_iq/services/resume_submission_service.dart';
import 'package:hire_iq/services/user_usage_service.dart';
import 'package:hire_iq/utils/app_theme.dart';
import 'package:hire_iq/utils/pdf_to_image_converter.dart';
import 'package:hire_iq/utils/toast.dart';
import 'package:hire_iq/widgets/analysis_screen/resume_upload.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

final isGeneratingJobDescProvider = StateProvider<bool>((ref) => false);

class AnalysisScreen extends ConsumerStatefulWidget {
  const AnalysisScreen({super.key});

  @override
  ConsumerState<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends ConsumerState<AnalysisScreen> {
  late var _formKey = GlobalKey<FormState>();
  final _fireStore = FirebaseFirestore.instance;
  late TextEditingController _jobTitleController = TextEditingController();
  late TextEditingController _jobDescController = TextEditingController();
  final activeUser = FirebaseAuth.instance.currentUser;
  PlatformFile? resumeFile;
  bool _isAnalyzing = false;
  String? fileError;
  String _selectedLanguage = 'English';
  String? _displayImagePath;

  @override
  void initState() {
    super.initState();
    _jobTitleController = TextEditingController();
    _jobDescController = TextEditingController();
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
      allowedExtensions: ["jpg", "pdf", "png"],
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
    _jobTitleController = TextEditingController();
    _jobDescController = TextEditingController();
    _formKey = GlobalKey<FormState>();

    setState(() {
      resumeFile = null;
      fileError = null;
      _selectedLanguage = 'English';
    });

    FocusScope.of(context).unfocus();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint(
        "After clear - Job desc: ${_jobDescController.text}, Job title: ${_jobTitleController.text}",
      );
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
        final re = ResumeExtractorService();
        final extractedText = await re.extractText(resumeFile!);

        if (extractedText == null) {
          showToastError("Unable to extract content from file");
          return;
        }

        final aiService = AiService();
        final analysisReport = await aiService.provideResumeAnalysisReport(
          resumeText: extractedText,
          jobTitle: _jobTitleController.text,
          jobDescription: _jobDescController.text,
          userId: activeUser!.uid,
          ref: ref,
          lang: _selectedLanguage,
        );

        final fileService = FileService();
        final filePath = resumeFile!.path!;
        String? publicId = "";
        List<String> imagesPath = [];

        if (['png', 'jpeg', 'jpg', "pdf"].contains(resumeFile!.extension)) {
          imagesPath = resumeFile!.extension! == "pdf"
              ? await convertPdfPagesToTempImageFiles(filePath)
              : [filePath];
          publicId = await fileService.uploadImage(imagesPath[0]);
        }

        final docRef = _fireStore.collection("resumeSubmissions").doc();
        final id = docRef.id;

        final resumeSubmission = ResumeSubmission(
          id: id,
          userId: _fireStore.doc("users/${activeUser!.uid}"),
          jobTitle: _jobTitleController.text,
          jobDescription: _jobDescController.text,
          resumeText: extractedText,
          analysisReport: analysisReport,
          createdAt: DateTime.now(),
          resumePublicId: publicId,
        );

        final resumeAnalysisService = ResumeSubmissionService();
        await resumeAnalysisService.insertResumeSubmission(resumeSubmission);

        _clearForm();
        setState(() {});
        await Future.delayed(Duration(milliseconds: 100));
        ref.invalidate(userResumeSubmissionsProvider);
        context.push("/analysis/$id");
      } catch (e) {
        showToastError("Error while analyzing resume : $e");
      } finally {
        setState(() {
          _isAnalyzing = false;
        });
      }
    }
  }

  Future<void> _openLinkedInJobs() async {
    final String url =
        'https://www.linkedin.com/jobs/search/?keywords=${Uri.encodeComponent(_jobTitleController.text)}';
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw Exception('Could not launch $url');
    }
  }

  Future<void> _openIndeedJobs() async {
    final String url =
        'https://www.indeed.com/jobs?q=${Uri.encodeComponent(_jobTitleController.text)}';
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw Exception('Could not launch $url');
    }
  }

  Future<void> _handleGenerateJobDescription() async {
    ref.read(isGeneratingJobDescProvider.notifier).state = true;
    try {
      if (_jobTitleController.text.isEmpty) return;

      final aiService = AiService();
      UserUsageService.incrementActiveUserAnalyses();
      final response = await aiService.generateJobDescription(
        _jobTitleController.text,
        ref,
      );

      _jobDescController.text = response;
      Navigator.pop(context);
    } catch (e) {
      debugPrint("Error $e");
      Fluttertoast.showToast(
        msg: "Error while generating job description : $e",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      rethrow;
    } finally {
      ref.read(isGeneratingJobDescProvider.notifier).state = false;
    }
  }

  Future _showModal() {
    return showModalBottomSheet(
      backgroundColor: Colors.white,
      context: context,
      builder: (context) {
        return Consumer(
          builder: (BuildContext context, WidgetRef ref, Widget? child) {
            final isGeneratingJobDesc = ref.watch(isGeneratingJobDescProvider);
            return SizedBox(
              width: double.infinity,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24, horizontal: 8),
                child: Column(
                  children: [
                    Text(
                      "Find job description",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Find and paste job description from popular job sites',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    SizedBox(height: 32),
                    Wrap(
                      spacing: 24,
                      children: [
                        GestureDetector(
                          onTap: _openLinkedInJobs,
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Center(
                              child: SvgPicture.asset(
                                'assets/icons/linkedin-logo.svg',
                                width: 32,
                                height: 32,
                              ),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: _openIndeedJobs,
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Center(
                              child: SvgPicture.asset(
                                'assets/icons/Indeed_logo.svg',
                                width: 32,
                                height: 32,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 32),

                    Container(
                      color: Colors.black.withOpacity(0.1),
                      height: 1.0,
                    ),
                    SizedBox(height: 32),
                    Text(
                      "Want to test ?",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Generate job description with AI",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 16),
                    FilledButton(
                      onPressed: isGeneratingJobDesc
                          ? null
                          : _handleGenerateJobDescription,
                      child: isGeneratingJobDesc
                          ? Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              spacing: 12,
                              children: [
                                Icon(LucideIcons.sparkles),
                                Text("Generate"),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _jobTitleBuilder() {
    final List<String> suggestions = popularJobTitles;
    return TypeAheadField<String>(
      controller: _jobTitleController,
      itemBuilder: (context, suggestion) => ListTile(title: Text(suggestion)),
      onSelected: (suggestion) {
        _jobTitleController.text = suggestion;
        setState(() {});
      },
      suggestionsCallback: (pattern) {
        return suggestions
            .where((s) => s.toLowerCase().contains(pattern.toLowerCase()))
            .toList();
      },
      hideOnUnfocus: true,
      builder: (context, controller, focusNode) => TextFormField(
        controller: _jobTitleController,
        focusNode: focusNode,
        decoration: const InputDecoration(
          hintText: "Which job do you want to apply for?",
        ),
        onChanged: (value) {
          debugPrint("Value $value");

          final exists = suggestions.any(
            (s) => s.toLowerCase() == value.toLowerCase(),
          );
          if (!exists) {
            _jobTitleController.text = value;
            setState(() {});
          }
        },
        validator: (value) =>
            value == null || value.isEmpty ? 'Please enter a job title' : null,
        onTapOutside: (event) {
          focusNode.unfocus();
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
                    AppColors.primary.withOpacity(0.6),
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
          child: Container(color: Colors.black.withOpacity(0.1), height: 1.0),
        ),
      ),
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              "Job Description",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (_jobTitleController.text.isNotEmpty) ...[
                              GestureDetector(
                                onTap: _showModal,
                                behavior: HitTestBehavior.translucent,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 8,
                                  ),
                                  child: RichText(
                                    text: TextSpan(
                                      text: 'Find job ads online',
                                      style: TextStyle(
                                        color: Colors.blue,
                                        decoration: TextDecoration.underline,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        TextFormField(
                          controller: _jobDescController,
                          keyboardType: TextInputType.multiline,
                          minLines: 4,
                          maxLines: 15,
                          maxLength: 2000,
                          decoration: InputDecoration(
                            hintText:
                                "Paste the exact job description from the job post (e.g., LinkedIn) or generate using AI.",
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
                          "Analysis Output Language",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        DropdownButtonFormField<String>(
                          value: _selectedLanguage,
                          decoration: const InputDecoration(
                            hintText: "Select output language",
                          ),
                          items:
                              <String>[
                                'English',
                                'French',
                                'Spanish',
                                'German',
                              ].map<DropdownMenuItem<String>>((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedLanguage = newValue!;
                            });
                          },
                          validator: (value) => value == null || value.isEmpty
                              ? 'Please select a language'
                              : null,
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
