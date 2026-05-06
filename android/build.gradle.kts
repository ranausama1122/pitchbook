plugins {
    // FIX: Using only the application plugin to avoid "already on classpath" library conflicts.
    id("com.android.application") version "8.11.1" apply false

    // FIX: Updated version to 2.2.20 to match your current environment/classpath
    id("org.jetbrains.kotlin.android") version "2.2.20" apply false

    id("com.google.gms.google-services") version "4.4.2" apply false
}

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

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}