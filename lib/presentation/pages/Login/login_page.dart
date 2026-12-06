import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:exploradores_multiverso/presentation/viewmodels/login_viewmodel.dart';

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
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.travel_explore, size: 72),
                const SizedBox(height: 16),
                Text(
                  'Exploradores del Multiverso',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 32),
                if (!vm.codigoEnviado) ...[
                  TextField(
                    controller: _celularController,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Número de celular',
                      prefixIcon: Icon(Icons.phone_android),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => vm.enviarCodigo(_celularController.text),
                    child: const Text('Enviar código'),
                  ),
                  if (vm.usuarios.isNotEmpty) ...[
                    const SizedBox(height: 32),
                    Text(
                      'Investigadores en este dispositivo',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    ...vm.usuarios.map(
                      (u) => Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Icon(u.utilizado == 1 ? Icons.lock_open : Icons.lock_outline),
                          ),
                          title: Text(_ocultar(u.celular)),
                          subtitle: Text(u.utilizado == 1 ? 'Sesión abierta' : 'Requiere código'),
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
                    ),
                  ],
                ] else ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text('Código enviado a ${vm.celular}'),
                          const SizedBox(height: 8),
                          Text(
                            'Código simulado: ${vm.codigoSimulado}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _codigoController,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Código de verificación',
                      prefixIcon: Icon(Icons.lock_outline),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: vm.cargando ? null : () => _verificar(vm),
                    child: vm.cargando
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Verificar'),
                  ),
                  TextButton(
                    onPressed: vm.cargando
                        ? null
                        : () {
                            _codigoController.clear();
                            vm.cambiarNumero();
                          },
                    child: const Text('Cambiar número'),
                  ),
                ],
                if (vm.mensajeError != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    vm.mensajeError!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}