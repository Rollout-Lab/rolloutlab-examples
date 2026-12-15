plugins {
    kotlin("jvm") version "2.5.0"
    application
}

dependencies {
    implementation("dev.rolloutlab:rolloutlab-android:0.1.0")
}


application {
    mainClass.set("DemoKt")
}

tasks.named<JavaExec>("run") {
    workingDir = projectDir
    // pass the live-mode settings through
    environment(System.getenv().filterKeys { it.startsWith("ROLLOUTLAB_") })
}
