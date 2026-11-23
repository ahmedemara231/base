allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

// ObjectBox 4.1.0 declares API 31 while its AndroidX dependencies require 34.
findProject(":objectbox_flutter_libs")?.let { objectBox ->
    objectBox.pluginManager.withPlugin("com.android.library") {
        objectBox.extensions
            .getByType(com.android.build.api.variant.LibraryAndroidComponentsExtension::class.java)
            .finalizeDsl { android ->
                android.compileSdk = maxOf(android.compileSdk ?: 0, 34)
            }
    }
}

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

// Match Kotlin's bytecode target to each Android plugin's Java target.
gradle.projectsEvaluated {
    rootProject.subprojects {
        if (plugins.hasPlugin("com.android.library")) {
            val javaTarget = extensions
                .findByType(com.android.build.gradle.BaseExtension::class.java)
                ?.compileOptions?.targetCompatibility?.toString()
                ?: JavaVersion.VERSION_1_8.toString()
            tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
                compilerOptions.jvmTarget.set(
                    org.jetbrains.kotlin.gradle.dsl.JvmTarget.fromTarget(javaTarget)
                )
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
