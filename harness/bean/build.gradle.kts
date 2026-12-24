// JMH harness for cardano-bean's Plutus VM (plutus-uplc), built as a subproject
// of the pinned bean checkout (see the build-bean stage in the Dockerfile).
// The root build enables strict dependency locking for every module, so this
// harness carries its own gradle.lockfile next to this file.

plugins {
    `java-library`
}

java {
    toolchain {
        languageVersion = JavaLanguageVersion.of(25)
    }
}

dependencies {
    implementation(project(":plutus-uplc"))
    val jmh = "1.37"
    implementation("org.openjdk.jmh:jmh-core:$jmh")
    annotationProcessor("org.openjdk.jmh:jmh-generator-annprocess:$jmh")
}

tasks.register<Jar>("jmhJar") {
    group = "benchmark"
    description = "Fat JMH benchmark JAR (all dependencies, JMH Main as entry point)."
    archiveClassifier.set("jmh")
    duplicatesStrategy = DuplicatesStrategy.EXCLUDE
    manifest {
        attributes["Main-Class"] = "org.openjdk.jmh.Main"
    }
    from(sourceSets["main"].output)
    // Some dependencies ship signed JARs; their signature files would fail
    // verification against this jar's merged manifest, so drop them.
    exclude("META-INF/*.SF", "META-INF/*.DSA", "META-INF/*.RSA", "META-INF/SIG-*")
    dependsOn(configurations.runtimeClasspath)
    from({
        configurations.runtimeClasspath.get().filter { it.name.endsWith(".jar") }.map { zipTree(it) }
    })
}
