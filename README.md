# 📱 Tiendita App

Sistema de gestión integral para micropymes desarrollado en **Flutter**. Una aplicación móvil completa para administrar inventario, ventas, clientes, proveedores y generar reportes detallados.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge\&logo=flutter\&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge\&logo=dart\&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-07405E?style=for-the-badge\&logo=sqlite\&logoColor=white)

## 📋 Tabla de Contenidos

* [Características](#-características)
* [Capturas de Pantalla](#-capturas-de-pantalla)
* [Requisitos Previos](#-requisitos-previos)
* [Instalación](#-instalación)
* [Configuración](#️-configuración)
* [Uso](#-uso)
* [Estructura del Proyecto](#-estructura-del-proyecto)
* [Tecnologías Utilizadas](#-tecnologías-utilizadas)
* [Credenciales de Acceso](#-credenciales-de-acceso)
* [Funcionalidades Detalladas](#-funcionalidades-detalladas)
* [Contribución](#-contribución)
* [Licencia](#-licencia)

## ✨ Características

### 🔐 Autenticación

* Sistema de login seguro
* Opción de recordar credenciales
* Gestión de sesiones

### 📦 Gestión de Inventario

* CRUD completo de productos
* Escaneo de códigos de barras
* Carga de imágenes de productos
* Alertas de stock bajo
* Búsqueda y filtros avanzados
* Control de stock mínimo

### 💰 Punto de Venta (POS)

* Interfaz intuitiva para ventas rápidas
* Escaneo de productos por código
* Múltiples métodos de pago
* Cálculo de impuestos
* Descuentos y promociones
* Historial detallado de ventas

### 👥 Gestión de Clientes

* Registro y edición
* Historial de compras
* Sistema de puntos

### 🚚 Gestión de Proveedores

* Registro de proveedores
* Historial de entregas
* Productos suministrados

### 📊 Reportes

* Ventas por período
* Productos más vendidos
* Exportación PDF y Excel
* Análisis de inventario

### ⚙️ Configuración

* Configuración de tienda
* Impuestos y descuentos
* Personalización general

## 📸 Capturas de Pantalla

*(Agrega aquí imágenes de tu app)*

## 🔧 Requisitos Previos

* Flutter SDK 3.0+
* Dart SDK 3.0+
* VS Code o Android Studio
* Git
* Android SDK (para móviles)
* Visual Studio con C++ (para Windows)

### Verificar instalación

```bash
flutter doctor
```

## 📥 Instalación

### 1. Clonar

```bash
git clone https://github.com/tu-usuario/tiendita_app.git
cd tiendita_app
```

### 2. Instalar dependencias

```bash
flutter pub get
```

### 3. Ejecutar

```bash
flutter run
```

## ⚙️ Configuración

Incluye permisos en Android, uso de SQLite y opciones para escritorio.

## 🚀 Uso

1. Inicia sesión con:

   * **Email:** [admin@tiendita.com](mailto:admin@tiendita.com)
   * **Contraseña:** admin123
2. Configura tu tienda
3. Agrega productos
4. Realiza ventas

## 📁 Estructura del Proyecto

```
tiendita_app/
├── lib/
│   ├── database/
│   ├── models/
│   ├── screens/
│   ├── services/
│   ├── widgets/
│   ├── utils/
│   └── main.dart
└── pubspec.yaml
```

## 🛠 Tecnologías Utilizadas

* Flutter 3+
* Dart 3+
* SQLite / Sqflite
* Provider
* Mobile Scanner
* Image Picker
* PDF + Excel generators

## 🔑 Acceso

**Admin por defecto:**

* Email: `admin@tiendita.com`
* Password: `admin123`

## 📚 Funcionalidades Detalladas

Incluye módulos de Inventario, Ventas, Clientes, Proveedores, Reportes, Configuración, Auth y Menú principal.

## 🔨 Compilación Release

```bash
flutter build apk --release
flutter build appbundle --release
flutter build windows --release
```

## 🐛 Solución de Problemas

Incluye errores comunes: permisos, sqflite_ffi y modo desarrollador.

## 🤝 Contribución

1. Fork
2. Crea una rama
3. Commit
4. Pull Request

## 📄 Licencia

MIT

## 👥 Autor

**Equipo 2** 
– Benites Rivera Osmar Enrique
- Cruz Pérez Heriberto Daniel
- Jiménez Ramírez Juan Pablo
- Pulido Méndez Evelyn Damarys
- Velasco Torres Sergio Sebastian

**Desarrollado con Flutter**
