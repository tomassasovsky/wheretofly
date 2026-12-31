import com.android.build.gradle.LibraryExtension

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

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
// AGP 8+ requires namespace on every Android library (some older plugins omit it).
subprojects {
    afterEvaluate {
        extensions.findByType(LibraryExtension::class.java)?.apply {
            if (namespace.isNullOrBlank()) {
                namespace = project.group.toString()
            }
            // wasm_run_flutter asks for API 31, lower than its AndroidX dependencies accept.
            if ((compileSdk ?: 0) < 36) {
                compileSdk = 36
            }
            // These two lint checks read comments and crash on Java 17 with AGP 9.3.
            lint.disable += listOf("EasterEgg", "StopShip")
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
