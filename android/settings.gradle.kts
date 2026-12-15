rootProject.name = "rolloutlab-example-android"

pluginManagement {
    repositories {
        gradlePluginPortal()
        mavenCentral()
    }
}

dependencyResolutionManagement {
    repositories {
        mavenCentral()
    }
}

// Inside the Rollout Lab monorepo, build the SDK from source. The published examples repo drops this folder,
// so there the dependency below comes from Maven Central, the way it does in your app.
if (file("../../packages/android").isDirectory) includeBuild("../../packages/android")
