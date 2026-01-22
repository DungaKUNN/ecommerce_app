import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../orders/data/orders_service.dart';
import '../../../core/routes/app_routes.dart';

class IzipayWebViewPage extends StatefulWidget {
  final String url;
  final Map<String, String> params;
  final String orderNumber;
  final String token;

  const IzipayWebViewPage({
    super.key,
    required this.url,
    required this.params,
    required this.orderNumber,
    required this.token,
  });

  @override
  State<IzipayWebViewPage> createState() => _IzipayWebViewPageState();
}

enum PaymentUiState { loading, waitingConfirmation, confirmed }

class _IzipayWebViewPageState extends State<IzipayWebViewPage> {
  PaymentUiState _uiState = PaymentUiState.loading;

  String get _statusMessage {
    switch (_uiState) {
      case PaymentUiState.loading:
        return "Conectando con Izipay…";
      case PaymentUiState.waitingConfirmation:
        return "Confirmando el pago, por favor espere…";
      case PaymentUiState.confirmed:
        return "Pago confirmado, redirigiendo…";
    }
  }

  late final WebViewController _controller;
  Timer? _timer;
  bool _checking = false;
  bool _completed = false;
  bool _paymentStarted = false;

  @override
  void initState() {
    super.initState();

    final html = '''
      <html>
        <body onload="document.forms[0].submit()">
          <form method="POST" action="${widget.url}">
            ${widget.params.entries.map((e) => '<input type="hidden" name="${e.key}" value="${e.value}"/>').join()}
          </form>
        </body>
      </html>
    ''';

    _controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..loadRequest(
            Uri.dataFromString(html, mimeType: 'text/html', encoding: utf8),
          )
          ..setNavigationDelegate(
            NavigationDelegate(
              onPageFinished: (url) {
                if (url.contains("card") || url.contains("payment")) {
                  _paymentStarted = true;
                }

                if (_uiState == PaymentUiState.loading) {
                  setState(() {
                    _uiState = PaymentUiState.waitingConfirmation;
                  });
                }
              },
              onNavigationRequest: (request) {
                final url = request.url;
                print("🌐 WEBVIEW URL: $url");

                if (url.contains("payment-cancel")) {
                  Navigator.pop(context, false);
                  return NavigationDecision.prevent;
                }

                if (url.contains("payment-success")) {
                  Navigator.pop(context, true);
                  return NavigationDecision.prevent;
                }

                return NavigationDecision.navigate;
              },
            ),
          );

    // ⏱ polling cada 2 segundos
    _timer = Timer.periodic(const Duration(seconds: 2), (_) {
      _checkOrderStatus();
    });
  }

  Future<void> _checkOrderStatus() async {
    if (_checking) return;
    _checking = true;

    try {
      final status = await OrdersService.getOrderStatus(
        token: widget.token,
        orderNumber: widget.orderNumber,
      );

      if (!mounted) return;

      // ✅ PAGO CONFIRMADO
      if (status == 'PAID' && !_completed) {
        _completed = true;
        _timer?.cancel();

        setState(() {
          _uiState = PaymentUiState.confirmed;
        });

        await Future.delayed(const Duration(milliseconds: 800));

        if (!mounted) return;
        Navigator.pop(context, true); // 🔥 DEVUELVE ÉXITO AL CHECKOUT
      }

      // ❌ PAGO FALLIDO
      if (status == 'FAILED' && !_completed) {
        _completed = true;
        _timer?.cancel();

        if (!mounted) return;
        Navigator.pop(context, false); // 🔥 DEVUELVE FALLO AL CHECKOUT
      }
    } catch (_) {
      // silencio → vuelve a intentar
    }

    _checking = false;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // 🔥 SI AÚN NO EMPEZÓ EL PAGO → DEJAR SALIR
        if (!_paymentStarted) {
          Navigator.pop(context, false);
          return false;
        }

        // ⛔ Ya ingresó tarjeta → proteger
        if (_uiState == PaymentUiState.waitingConfirmation) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                "Si ya ingresaste los datos de tu tarjeta, espera un momento…",
              ),
            ),
          );
          return false;
        }

        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Pago seguro con Izipay"),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              Navigator.pop(context, false);
            },
          ),
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: _controller),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(12),
                color: Colors.black.withOpacity(0.6),
                child: Text(
                  _statusMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
