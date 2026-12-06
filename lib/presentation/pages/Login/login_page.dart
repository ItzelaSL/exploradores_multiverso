import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:exploradores_multiverso/core/config/tema.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/login_viewmodel.dart';
import 'package:exploradores_multiverso/presentation/widgets/portal.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _celularController = TextEditingController();
  final _codigoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LoginViewModel>().reiniciar();
    });
  }

  @override
  void dispose() {
    _celularController.dispose();
    _codigoController.dispose();
    super.dispose();
  }

  Future<void> _verificar(LoginViewModel vm) async {
    final ok = await vm.verificarCodigo(_codigoController.text);
    if (!mounted || !ok) return;
    Navigator.pushReplacementNamed(context, '/inicio');
  }

  String _ocultar(String numero) {
    if (numero.length < 10) return numero;
    return '${numero.substring(0, 2)}••••${numero.substring(6)}';
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LoginViewModel>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: Portal(tamano: 128)),
                const SizedBox(height: 28),
                Text(
                  'Exploradores\ndel Multiverso',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AppColores.verdePortal,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  vm.codigoEnviado
                      ? 'Confirma tu identidad para continuar'
                      : 'Identifícate con tu número de celular',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColores.textoSuave),
                ),
                const SizedBox(height: 32),
                if (!vm.codigoEnviado) ..._pasoCelular(vm) else ..._pasoCodigo(vm),
                if (vm.mensajeError != null && vm.mensajeError!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _MensajeError(texto: vm.mensajeError!),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _pasoCelular(LoginViewModel vm) {
    return [
      TextField(
        controller: _celularController,
        keyboardType: TextInputType.phone,
        maxLength: 10,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(
          labelText: 'Número de celular',
          prefixIcon: Icon(Icons.phone_android),
          counterText: '',
        ),
      ),
      const SizedBox(height: 16),
      FilledButton.icon(
        onPressed: () => vm.enviarCodigo(_celularController.text),
        icon: const Icon(Icons.send_rounded),
        label: const Text('Enviar código'),
      ),
      if (vm.usuarios.isNotEmpty) ...[
        const SizedBox(height: 36),
        const Row(
          children: [
            Icon(Icons.group_outlined, color: AppColores.cianRick, size: 20),
            SizedBox(width: 8),
            Text(
              'Investigadores en este dispositivo',
              style: TextStyle(color: AppColores.cianRick, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...vm.usuarios.map((u) {
          final abierta = u.utilizado == 1;
          final color = abierta ? AppColores.verdePortal : AppColores.amarilloMorty;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.16),
                  child: Icon(abierta ? Icons.lock_open : Icons.lock_outline, color: color),
                ),
                title: Text(
                  _ocultar(u.celular),
                  style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1),
                ),
                subtitle: Text(
                  abierta ? 'Sesión abierta' : 'Requiere código',
                  style: TextStyle(color: color, fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final entro = await vm.entrarConCuenta(u);
                  if (!mounted) return;
                  if (entro) {
                    Navigator.pushReplacementNamed(context, '/inicio');
                  } else {
                    _celularController.text = u.celular;
                  }
                },
              ),
            ),
          );
        }),
      ],
    ];
  }

  List<Widget> _pasoCodigo(LoginViewModel vm) {
    return [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColores.amarilloMorty.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(AppTema.radio),
          border: Border.all(color: AppColores.amarilloMorty.withValues(alpha: 0.6)),
        ),
        child: Column(
          children: [
            Text(
              'Código enviado a ${vm.celular}',
              style: const TextStyle(color: AppColores.textoSuave),
            ),
            const SizedBox(height: 10),
            const Text(
              'Código simulado',
              style: TextStyle(color: AppColores.amarilloMorty, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              vm.codigoSimulado ?? '',
              style: const TextStyle(
                color: AppColores.amarilloMorty,
                fontSize: 34,
                fontWeight: FontWeight.w900,
                letterSpacing: 10,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      TextField(
        controller: _codigoController,
        keyboardType: TextInputType.number,
        maxLength: 4,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 22, letterSpacing: 8, fontWeight: FontWeight.w700),
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(
          labelText: 'Código de verificación',
          prefixIcon: Icon(Icons.lock_outline),
          counterText: '',
        ),
      ),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: vm.cargando ? null : () => _verificar(vm),
        child: vm.cargando
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColores.espacio),
              )
            : const Text('Verificar'),
      ),
      const SizedBox(height: 8),
      TextButton.icon(
        onPressed: vm.cargando
            ? null
            : () {
                _codigoController.clear();
                vm.cambiarNumero();
              },
        icon: const Icon(Icons.arrow_back),
        label: const Text('Cambiar número'),
      ),
    ];
  }
}

class _MensajeError extends StatelessWidget {
  final String texto;

  const _MensajeError({required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColores.muerto.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColores.muerto, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(texto, style: const TextStyle(color: AppColores.muerto)),
          ),
        ],
      ),
    );
  }
}
