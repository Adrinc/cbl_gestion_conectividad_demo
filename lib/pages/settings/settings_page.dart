import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../helpers/constants.dart';
import '../../providers/providers.dart';
import '../../theme/theme.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final settingsProvider = context.watch<SettingsProvider>();
    final deviceWidth = MediaQuery.of(context).size.width;
    final isMobile = deviceWidth <= mobileSize;

    return Scaffold(
      backgroundColor: theme.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Configuración del Sistema',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: theme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ajusta las preferencias de red, visualización e integraciones',
              style: TextStyle(
                fontSize: 14,
                color: theme.textSecondary,
              ),
            ),

            const SizedBox(height: 32),

            // Network Settings Section
            _buildSection(
              theme,
              'Configuración de Red',
              Icons.settings_ethernet,
              theme.primary,
              [
                _buildSettingItem(
                  theme,
                  'Perfil QoS por Defecto',
                  'Perfil aplicado automáticamente a nuevos dispositivos',
                  DropdownButton<String>(
                    value: settingsProvider.defaultQoSProfile,
                    isExpanded: isMobile,
                    underline: Container(
                      height: 1,
                      color: theme.border,
                    ),
                    icon: Icon(Icons.arrow_drop_down, color: theme.primary),
                    dropdownColor: theme.surface,
                    items: [
                      DropdownMenuItem(
                        value: 'residential_standard',
                        child: Text(
                          'Residential Standard (50 Mbps)',
                          style: TextStyle(color: theme.textPrimary),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'residential_premium',
                        child: Text(
                          'Residential Premium (200 Mbps)',
                          style: TextStyle(color: theme.textPrimary),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'business_basic',
                        child: Text(
                          'Business Basic (500 Mbps)',
                          style: TextStyle(color: theme.textPrimary),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'business_enterprise',
                        child: Text(
                          'Business Enterprise (1 Gbps)',
                          style: TextStyle(color: theme.textPrimary),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        settingsProvider.setDefaultQoSProfile(value);
                      }
                    },
                  ),
                ),
                const SizedBox(height: 24),
                _buildSliderSetting(
                  theme,
                  'Umbral de Latencia',
                  'Alerta cuando la latencia supera este valor',
                  settingsProvider.latencyThreshold,
                  10,
                  200,
                  'ms',
                  (value) => settingsProvider.setLatencyThreshold(value),
                ),
                const SizedBox(height: 24),
                _buildSliderSetting(
                  theme,
                  'Umbral de Pérdida de Paquetes',
                  'Alerta cuando la pérdida de paquetes supera este valor',
                  settingsProvider.packetLossThreshold,
                  1,
                  20,
                  '%',
                  (value) => settingsProvider.setPacketLossThreshold(value),
                ),
                const SizedBox(height: 24),
                _buildSliderSetting(
                  theme,
                  'Umbral de Uptime Mínimo',
                  'Alerta cuando el uptime cae debajo de este valor',
                  settingsProvider.uptimeThreshold,
                  50,
                  100,
                  '%',
                  (value) => settingsProvider.setUptimeThreshold(value),
                ),
                const SizedBox(height: 24),
                _buildSliderSetting(
                  theme,
                  'Intervalo de Actualización del Mapa',
                  'Frecuencia de actualización de datos en el mapa',
                  settingsProvider.mapRefreshInterval.toDouble(),
                  10,
                  120,
                  's',
                  (value) =>
                      settingsProvider.setMapRefreshInterval(value.toInt()),
                  divisions: 22,
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Display Settings Section
            _buildSection(
              theme,
              'Configuración de Visualización',
              Icons.visibility,
              theme.secondary,
              [
                _buildSettingItem(
                  theme,
                  'Proveedor de Tiles del Mapa',
                  'Selecciona el tipo de mapa a mostrar',
                  DropdownButton<String>(
                    value: settingsProvider.mapTileProvider,
                    isExpanded: isMobile,
                    underline: Container(
                      height: 1,
                      color: theme.border,
                    ),
                    icon: Icon(Icons.arrow_drop_down, color: theme.secondary),
                    dropdownColor: theme.surface,
                    items: [
                      DropdownMenuItem(
                        value: 'osm',
                        child: Row(
                          children: [
                            Icon(Icons.map, size: 18, color: theme.primary),
                            const SizedBox(width: 8),
                            Text(
                              'OpenStreetMap Standard',
                              style: TextStyle(color: theme.textPrimary),
                            ),
                          ],
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'osm_humanitarian',
                        child: Row(
                          children: [
                            Icon(Icons.public, size: 18, color: theme.warning),
                            const SizedBox(width: 8),
                            Text(
                              'OpenStreetMap Humanitarian',
                              style: TextStyle(color: theme.textPrimary),
                            ),
                          ],
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'satellite',
                        child: Row(
                          children: [
                            Icon(Icons.satellite_alt,
                                size: 18, color: theme.accent),
                            const SizedBox(width: 8),
                            Text(
                              'Esri Satellite (World Imagery)',
                              style: TextStyle(color: theme.textPrimary),
                            ),
                          ],
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        settingsProvider.setMapTileProvider(value);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                Icon(Icons.check_circle, color: theme.surface),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Mapa actualizado a ${settingsProvider.tileProviderName}. Ve al Network Map para ver cambios.',
                                  ),
                                ),
                              ],
                            ),
                            backgroundColor: theme.success,
                            duration: const Duration(seconds: 3),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Visibilidad de KPIs',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: theme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Controla qué indicadores se muestran en las páginas',
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                _buildCheckboxSetting(
                  theme,
                  'Mostrar KPI de Dispositivos',
                  'Total, Online, Offline',
                  settingsProvider.showDeviceKpi,
                  (value) => settingsProvider.setShowDeviceKpi(value ?? true),
                ),
                _buildCheckboxSetting(
                  theme,
                  'Mostrar KPI de Salud de Red',
                  'Network Health Score',
                  settingsProvider.showNetworkHealthKpi,
                  (value) =>
                      settingsProvider.setShowNetworkHealthKpi(value ?? true),
                ),
                _buildCheckboxSetting(
                  theme,
                  'Mostrar KPI de Alertas',
                  'Alertas Activas, Críticas',
                  settingsProvider.showAlertsKpi,
                  (value) => settingsProvider.setShowAlertsKpi(value ?? true),
                ),
                _buildCheckboxSetting(
                  theme,
                  'Mostrar KPI de Ubicaciones',
                  'Locations, Consumption',
                  settingsProvider.showLocationKpi,
                  (value) => settingsProvider.setShowLocationKpi(value ?? true),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Integration Settings Section (Locked)
            _buildSection(
              theme,
              'Configuración de Integraciones',
              Icons.integration_instructions,
              theme.accent,
              [
                Row(
                  children: [
                    Icon(Icons.lock, size: 16, color: theme.warning),
                    const SizedBox(width: 8),
                    Text(
                      'Opciones bloqueadas en modo demo',
                      style: TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: theme.warning,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildLockedInput(
                  theme,
                  'API Endpoint',
                  settingsProvider.apiEndpoint,
                  Icons.api,
                ),
                const SizedBox(height: 16),
                _buildLockedInput(
                  theme,
                  'Webhook URL',
                  settingsProvider.webhookUrl,
                  Icons.webhook,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.warning.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: theme.warning.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: theme.warning, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Las integraciones están disponibles en la versión empresarial. Contacta a CBLuna para más información.',
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Reset to Defaults Button
            Center(
              child: OutlinedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      backgroundColor: theme.surface,
                      title: Text(
                        'Restablecer Configuración',
                        style: TextStyle(color: theme.textPrimary),
                      ),
                      content: Text(
                        '¿Estás seguro de que deseas restablecer todas las configuraciones a sus valores por defecto?',
                        style: TextStyle(color: theme.textSecondary),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(
                            'Cancelar',
                            style: TextStyle(color: theme.textSecondary),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            settingsProvider.resetToDefaults();
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Row(
                                  children: [
                                    Icon(Icons.check_circle,
                                        color: theme.surface),
                                    const SizedBox(width: 12),
                                    const Text('Configuración restablecida'),
                                  ],
                                ),
                                backgroundColor: theme.success,
                                duration: const Duration(seconds: 2),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.error,
                            foregroundColor: theme.surface,
                          ),
                          child: const Text('Restablecer'),
                        ),
                      ],
                    ),
                  );
                },
                icon: Icon(Icons.restore, color: theme.error),
                label: Text(
                  'Restablecer a Valores por Defecto',
                  style: TextStyle(color: theme.error),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: theme.error),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    AppTheme theme,
    String title,
    IconData icon,
    Color iconColor,
    List<Widget> children,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.border),
        boxShadow: [
          BoxShadow(
            color: theme.textPrimary.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 16),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: theme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSettingItem(
    AppTheme theme,
    String label,
    String description,
    Widget control,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: theme.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: TextStyle(
            fontSize: 12,
            color: theme.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        control,
      ],
    );
  }

  Widget _buildSliderSetting(
    AppTheme theme,
    String label,
    String description,
    double value,
    double min,
    double max,
    String unit,
    Function(double) onChanged, {
    int? divisions,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: theme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: theme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: theme.primary.withOpacity(0.3)),
              ),
              child: Text(
                '${value.toStringAsFixed(unit == 's' ? 0 : 1)} $unit',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: theme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: theme.primary,
            inactiveTrackColor: theme.border,
            thumbColor: theme.primary,
            overlayColor: theme.primary.withOpacity(0.2),
            valueIndicatorColor: theme.primary,
            valueIndicatorTextStyle: TextStyle(color: theme.surface),
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions ?? ((max - min) ~/ (unit == 's' ? 10 : 1)),
            label: '${value.toStringAsFixed(unit == 's' ? 0 : 1)} $unit',
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildCheckboxSetting(
    AppTheme theme,
    String label,
    String description,
    bool value,
    Function(bool?) onChanged,
  ) {
    return CheckboxListTile(
      value: value,
      onChanged: onChanged,
      title: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: theme.textPrimary,
        ),
      ),
      subtitle: Text(
        description,
        style: TextStyle(
          fontSize: 12,
          color: theme.textSecondary,
        ),
      ),
      activeColor: theme.primary,
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
    );
  }

  Widget _buildLockedInput(
    AppTheme theme,
    String label,
    String value,
    IconData icon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: theme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: TextEditingController(text: value),
          enabled: false,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: theme.textSecondary),
            suffixIcon: Icon(Icons.lock, color: theme.warning),
            filled: true,
            fillColor: theme.background,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: theme.border),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: theme.border),
            ),
          ),
          style: TextStyle(
            color: theme.textSecondary,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}
