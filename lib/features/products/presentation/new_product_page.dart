import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/network/api_client.dart';
import '../../auth/presentation/session_controller.dart';
import '../../stock/domain/catalog.dart';
import '../../stock/presentation/catalog_controller.dart';
import '../data/products_api.dart';
import 'category_picker.dart';
import 'photo_taker.dart';

/// "Código no registrado → crear aquí": the few fields someone holding the
/// pack can fill, the same as on the web. The admin completes the rest there.
/// Pops true once the product is in the POS.
class NewProductPage extends ConsumerStatefulWidget {
  const NewProductPage({super.key, required this.barcode});

  final String barcode;

  @override
  ConsumerState<NewProductPage> createState() => _NewProductPageState();
}

class _NewProductPageState extends ConsumerState<NewProductPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _price = TextEditingController();
  Category? _category;
  Uint8List? _photo;
  String? _photoError;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    FocusScope.of(context).unfocus();
    try {
      final photo = await ref.read(photoTakerProvider)();
      if (!mounted || photo == null) return;
      setState(() {
        _photo = photo;
        _photoError = null;
      });
    } on PlatformException {
      if (!mounted) return;
      setState(() => _photoError = 'No se pudo abrir la cámara. Puedes registrar sin foto.');
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (_saving || !_form.currentState!.validate()) return;
    final token = ref.read(sessionProvider).session?.token;
    if (token == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final sync = ref.read(catalogSyncProvider.notifier);
    try {
      await ref
          .read(productsApiProvider)
          .register(
            token,
            barcode: widget.barcode,
            name: _name.text.trim(),
            categoryId: _category!.id,
            price: _priceText,
            photo: _photo,
          );
      // Brings it to the phone, so the scanner already knows it.
      await sync.syncAfterChange();
      if (mounted) context.pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error.kind == ApiErrorKind.offline
            ? 'Sin conexión con el POS. No cierres esta pantalla: vuelve a intentarlo cuando regrese.'
            : error.message;
      });
      if (error.kind == ApiErrorKind.unauthorized) {
        await ref.read(sessionProvider.notifier).expire(token, error.message);
      } else if (error.kind == ApiErrorKind.rejected) {
        // Perhaps someone just registered it: the scanner will show it.
        unawaited(sync.syncAfterChange());
      }
    }
  }

  // "2,50" is as good as "2.50".
  String get _priceText => _price.text.trim().replaceAll(',', '.');

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(catalogProvider).value?.allCategories ?? const <Category>[];

    return PopScope(
      // Leaving midway would hide whether it was registered.
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 64,
          backgroundColor: AppColors.navy,
          foregroundColor: Colors.white,
          title: const Text(
            'Producto nuevo',
            style: TextStyle(fontFamily: headingFont, fontSize: 20, fontWeight: FontWeight.w800),
          ),
        ),
        body: SafeArea(
          child: Form(
            key: _form,
            // Not a lazy list: every field must exist to be checked.
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PhotoTile(photo: _photo, onTap: _saving ? null : _takePhoto),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Código escaneado',
                              style: TextStyle(fontSize: 13, color: AppColors.mutedForeground),
                            ),
                            Text(
                              widget.barcode,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'La foto es opcional. Que se vea el empaque de frente.',
                              style: TextStyle(fontSize: 13, color: AppColors.mutedForeground),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (_photoError case final message?) _ErrorBox(message),
                  const _Label('Nombre'),
                  TextFormField(
                    key: const Key('product-name'),
                    controller: _name,
                    maxLength: 120,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                    decoration: const InputDecoration(
                      hintText: 'Chocolate Sublime clásico 30 g',
                      helperText: 'Marca, variedad y tamaño.',
                      counterText: '',
                    ),
                    validator: (value) => (value ?? '').trim().length < 2
                        ? 'Escribe el nombre como figura en el empaque.'
                        : null,
                  ),
                  const _Label('Categoría'),
                  CategoryField(
                    categories: categories,
                    value: _category,
                    onChanged: (category) => setState(() => _category = category),
                  ),
                  const _Label('Precio de venta por unidad'),
                  TextFormField(
                    key: const Key('product-price'),
                    controller: _price,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                    autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                    decoration: const InputDecoration(prefixText: 'S/ ', hintText: '2.50'),
                    validator: (_) => (double.tryParse(_priceText) ?? 0) <= 0
                        ? 'Escribe el precio al que se vende una unidad.'
                        : null,
                  ),
                  if (_error case final message?) _ErrorBox(message),
                  const SizedBox(height: 28),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_saving ? 'Registrando…' : 'Registrar producto'),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Se guarda sin stock. El administrador puede completar los demás datos en la web.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppColors.mutedForeground),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 6),
    child: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
  );
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE4E6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(message, style: const TextStyle(color: Color(0xFF9F1239))),
    ),
  );
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({required this.photo, required this.onTap});

  final Uint8List? photo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: photo == null ? 'Tomar foto' : 'Cambiar foto',
      excludeSemantics: true,
      child: Material(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const Key('take-photo'),
          onTap: onTap,
          child: SizedBox.square(
            dimension: 112,
            child: photo == null
                ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.photo_camera_outlined, size: 32, color: AppColors.navy),
                      SizedBox(height: 6),
                      Text(
                        'Tomar foto',
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  )
                : Image.memory(photo!, fit: BoxFit.cover, cacheWidth: 400),
          ),
        ),
      ),
    );
  }
}
