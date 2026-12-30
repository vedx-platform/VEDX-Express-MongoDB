allprojects {

    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()

rootProject.layout.buildDirectory
    .value(newBuildDir)

subprojects {

    val newSubprojectBuildDir =
        newBuildDir.dir(project.name)

    project.layout.buildDirectory
        .value(newSubprojectBuildDir)
}

subprojects {

    afterEvaluate {
        project.extensions.findByType<com.android.build.gradle.BaseExtension>()?.let { ext ->
            ext.compileOptions.sourceCompatibility = JavaVersion.VERSION_21
            ext.compileOptions.targetCompatibility = JavaVersion.VERSION_21
        }
    }

    project.evaluationDependsOn(":app")

    tasks.withType<JavaCompile>().configureEach {
        sourceCompatibility = "21"
        targetCompatibility = "21"
    }

    tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
        compilerOptions {
            jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_21)
        }
    }
}

tasks.register<Delete>("clean") {

    delete(rootProject.layout.buildDirectory)
}