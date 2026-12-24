import 'package:e_penting/app/cubits/survey/survey_cubit.dart';
import 'package:e_penting/app/cores/utils/app_env.dart';
import 'package:e_penting/app/cores/utils/consts/app_strings.dart';
import 'package:e_penting/app/widgets/base_button.dart';
import 'package:e_penting/app/widgets/base_handlestate.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class SurveyView extends StatefulWidget {
  const new({super.key});

  @override
  State<SurveyView> createState() => _SurveyViewState();
}

class _SurveyViewState extends State<SurveyView> {
  final WebUri _initialUri = WebUri('${AppEnv.prodBaseUrl}/survei');
  InAppWebViewController? _webViewController;
  bool _isLoading = true;
  bool _isSubmitted = false;
  bool _hasError = false;

  @override
  void dispose() {
    _webViewController = null;
    super.dispose();
  }

  Future<void> _retry() async {
    if (!mounted) return;

    setState(() {
      _hasError = false;
      _isLoading = true;
    });

    try {
      await _webViewController?.loadUrl(
        urlRequest: URLRequest(url: _initialUri),
      );
    } catch (e) {
      if (kDebugMode) print('Survey WebView Retry Error: $e');
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  void _markSubmitted() {
    if (!_isSubmitted && mounted) {
      setState(() {
        _isSubmitted = true;
        _hasError = false;
      });

      context.read<SurveyCubit>().markHasRating();
    }
  }

  void _checkIfSurveySubmitted(String? url, String? method) {
    if (url == null) return;
    if (method != null && method.toUpperCase() != 'POST') return;

    try {
      final uri = Uri.parse(url);
      final isCorrectDomain = uri.host.contains('surveidigital.spbe.go.id');
      final isCorrectPath =
          uri.path.contains('/survey/') && uri.path.contains('/submit');

      if (kDebugMode) {
        print(
          'Survey Intercepted: method=$method, host=${uri.host}, path=${uri.path}',
        );
      }

      if (isCorrectDomain && isCorrectPath) {
        _markSubmitted();
      }
    } catch (e) {
      if (kDebugMode) print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canCloseSurvey = _isSubmitted || _hasError;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  SafeArea(
                    bottom: false,
                    child: InAppWebView(
                      initialUrlRequest: URLRequest(url: _initialUri),
                      initialSettings: InAppWebViewSettings(
                        useShouldInterceptRequest: true,
                        useShouldInterceptFetchRequest: true,
                        useShouldInterceptAjaxRequest: true,
                        javaScriptEnabled: true,
                      ),
                      onWebViewCreated: (controller) {
                        _webViewController = controller;
                      },
                      onLoadStart: (controller, url) {
                        if (!mounted) return;

                        setState(() {
                          _isLoading = true;
                          _hasError = false;
                        });
                      },
                      onLoadStop: (controller, url) async {
                        if (!mounted) return;

                        setState(() {
                          _isLoading = false;
                        });
                      },
                      onReceivedError: (controller, request, error) {
                        if (!(request.isForMainFrame ?? true) || _isSubmitted) {
                          return;
                        }
                        if (error.type == WebResourceErrorType.CANCELLED) {
                          return;
                        }

                        if (kDebugMode) {
                          print(
                            'Survey WebView Error: type=${error.type}, desc=${error.description}, url=${request.url}',
                          );
                        }

                        if (!mounted) return;

                        setState(() {
                          _isLoading = false;
                          _hasError = true;
                        });
                      },
                      onReceivedHttpError: (controller, request, errorResponse) {
                        final statusCode = errorResponse.statusCode ?? 0;
                        if (!(request.isForMainFrame ?? true) ||
                            statusCode < 400 ||
                            _isSubmitted) {
                          return;
                        }

                        if (kDebugMode) {
                          print(
                            'Survey WebView HTTP Error: status=$statusCode, url=${request.url}',
                          );
                        }

                        if (!mounted) return;

                        setState(() {
                          _isLoading = false;
                          _hasError = true;
                        });
                      },
                      shouldInterceptRequest: (controller, request) async {
                        _checkIfSurveySubmitted(
                          request.url.toString(),
                          request.method,
                        );

                        return null;
                      },
                      shouldInterceptFetchRequest:
                          (controller, fetchRequest) async {
                            _checkIfSurveySubmitted(
                              fetchRequest.url?.toString(),
                              fetchRequest.method,
                            );

                            return null;
                          },
                      shouldInterceptAjaxRequest:
                          (controller, ajaxRequest) async {
                            _checkIfSurveySubmitted(
                              ajaxRequest.url?.toString(),
                              ajaxRequest.method,
                            );

                            return null;
                          },
                      onConsoleMessage: (controller, consoleMessage) {
                        if (kDebugMode) {
                          print(
                            'Survey WebView Console: ${consoleMessage.message}',
                          );
                        }
                        final msg = consoleMessage.message.toLowerCase();
                        if (msg.contains('completed') ||
                            msg.contains('anda sudah mengisi survei ini') ||
                            msg.contains('survey telah berhasil')) {
                          _markSubmitted();
                        }
                      },
                      onJsAlert: (controller, jsAlertRequest) async {
                        final msg = jsAlertRequest.message?.toLowerCase() ?? '';
                        if (msg.contains('selesai') ||
                            msg.contains('terima kasih')) {
                          _markSubmitted();
                        }
                        return null;
                      },
                    ),
                  ),
                  if (_hasError) ...[
                    Positioned.fill(
                      child: ColoredBox(
                        color: Colors.white,
                        child: SafeArea(
                          bottom: false,
                          child: Padding(
                            padding: const .all(16),
                            child: BaseHandleState(
                              handleType: .error,
                              lottieWidth: 160,
                              errorMessage: AppStrings.unknownErrorApiMessage,
                              onRefetch: _retry,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (_isLoading && !_hasError) ...[
                    const Positioned.fill(
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ],
                ],
              ),
            ),
            if (canCloseSurvey) ...[
              SizedBox(
                width: .infinity,
                child: Material(
                  elevation: 1,
                  color: Colors.white,
                  clipBehavior: .antiAlias,
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const .symmetric(vertical: 10, horizontal: 16),
                      child: BaseButton(
                        label: _hasError
                            ? 'Tutup Survey Sementara'
                            : 'Tutup Survey',
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
