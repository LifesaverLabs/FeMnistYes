allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url "${project.projectDir}/libs" } // Plugin's local libs directory
        maven { url "${project(":flutter_wake_word").projectDir}/libs" }
        maven { url("${project(':flutter_wake_word').projectDir}/libs") } 
        maven {
            url("${project(':flutter_wake_word').projectDir}/libs")
        }
        mavenLocal()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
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
