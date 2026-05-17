# Simulador_Colas_APK

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)

Una aplicación desarrollada en Flutter para el análisis y resolución de problemas de **Teoría de Colas** aplicados a la Investigación de Operaciones. La aplicación permite modelar sistemas de colas utilizando la notación de Kendall y calcula métricas clave de rendimiento con una interfaz gráfica moderna, elegante e intuitiva.

## Características Principales

*   **Soporte de Modelos**: Análisis nativo para modelos de colas **M/M/1** y **M/M/s** (Llegadas de Poisson, tiempos de servicio exponenciales, 1 o *s* servidores).
*   **Parámetros Dinámicos**: Entrada rápida para la tasa de llegada (λ), la tasa de servicio (μ) y el número de servidores (s).
*   **Cálculo Inmediato de Métricas**:
    *   **ρ (Rho)**: Factor de utilización del sistema.
    *   **P₀**: Probabilidad de que el sistema esté totalmente vacío.
    *   **Lq**: Número esperado de clientes esperando en la cola.
    *   **Ls**: Número esperado de clientes en todo el sistema.
    *   **Wq**: Tiempo esperado que pasa un cliente en la cola.
    *   **Ws**: Tiempo esperado que pasa un cliente en todo el sistema.
*   **Generación de Reportes PDF**: Exportación a PDF de los resultados obtenidos, donde se incluyen de forma detallada los valores y las **ecuaciones matemáticas exactas** que se usaron para llegar al resultado.

## Instalación y Uso

Para correr este proyecto en tu máquina local, necesitas tener instalado el SDK de Flutter.

1.  **Clonar el repositorio**:
    ```bash
    git clone https://github.com/HugoAndres23/Simulador_Colas_APK.git
    ```
2.  **Entrar al directorio del proyecto**:
    ```bash
    cd Simulador_Colas_APK
    ```
3.  **Obtener las dependencias**:
    ```bash
    flutter pub get
    ```
4.  **Ejecutar la aplicación**:
    ```bash
    flutter run
    ```
    *Nota: Puedes compilar el APK para Android usando `flutter build apk`.*

## Tecnologías y Librerías Utilizadas

*   **Framework**: [Flutter](https://flutter.dev/) (Material 3).
*   **Manejo de Estado**: [Provider](https://pub.dev/packages/provider).
*   **Generación de PDFs**: [pdf](https://pub.dev/packages/pdf) y [printing](https://pub.dev/packages/printing).
*   **Tipografía**: [google_fonts](https://pub.dev/packages/google_fonts) (Inter y JetBrains Mono).

## Estructura del Proyecto

El proyecto está diseñado siguiendo una arquitectura limpia y separada por funcionalidades (Feature-first):

*   `domain/models/`: Contiene la lógica matemática pura (Ecuaciones de colas) en `queue_system.dart`.
*   `presentation/pages/`: Contiene la UI de la aplicación, como `input_page.dart`.
*   `presentation/providers/`: Contiene `queue_provider.dart` para conectar la UI con la lógica de negocio.
*   `utils/`: Archivos de ayuda y servicios secundarios, como `pdf_service.dart`.