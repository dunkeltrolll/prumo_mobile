import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasKeyProperties = keystorePropertiesFile.exists()
if (hasKeyProperties) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

android {
    namespace = "com.prumo.prumo_mobile"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.prumo.prumo_mobile"
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasKeyProperties) {
            create("release") {
                val storeFilePath = keystoreProperties.getProperty("storeFile")?.trim()
                val storePass = keystoreProperties.getProperty("storePassword")?.trim()
                val alias = keystoreProperties.getProperty("keyAlias")?.trim()
                val keyPass = keystoreProperties.getProperty("keyPassword")?.trim()
                if (storeFilePath.isNullOrEmpty() || storePass.isNullOrEmpty() ||
                    alias.isNullOrEmpty() || keyPass.isNullOrEmpty()
                ) {
                    throw GradleException(
                        "android/key.properties está incompleto. Preencha storeFile, storePassword, keyAlias e keyPassword seguindo docs/INSTALAR-E-ATUALIZAR.md."
                    )
                }
                val resolvedStore = file(storeFilePath)
                if (!resolvedStore.exists()) {
                    throw GradleException(
                        "Arquivo de chave (.jks) não encontrado em: $storeFilePath. Confira o caminho em android/key.properties."
                    )
                }
                storeFile = resolvedStore
                storePassword = storePass
                keyAlias = alias
                keyPassword = keyPass
            }
        }
    }

    buildTypes {
        release {
            if (hasKeyProperties) {
                signingConfig = signingConfigs.getByName("release")
            } else {
                val requireKey = project.findProperty("requireReleaseKey")?.toString() == "true" ||
                    System.getenv("PRUMO_REQUIRE_RELEASE_KEY") == "true"
                if (requireKey) {
                    throw GradleException(
                        "android/key.properties não encontrado. Crie sua chave própria seguindo docs/INSTALAR-E-ATUALIZAR.md antes de gerar o APK final."
                    )
                }
                logger.warn(
                    "AVISO PRUMO: android/key.properties ainda não existe — assinando temporariamente com a chave de depuração. Siga docs/INSTALAR-E-ATUALIZAR.md para configurar sua chave própria."
                )
                signingConfig = signingConfigs.getByName("debug")
            }
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
