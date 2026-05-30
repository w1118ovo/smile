allprojects {
    repositories {
        // 恢复核心官方仓库（优先级高于镜像）
        google() // Google 官方仓库（必须有，安卓核心依赖）
        mavenCentral() // 中央仓库（Kotlin 依赖的主要来源）

        // 保留阿里云镜像作为补充（去掉 jcenter 镜像，因为已停更）
        maven { url = uri("https://maven.aliyun.com/repository/google") }
        maven { url = uri("https://maven.aliyun.com/repository/public") }

        // 注释/删除 jcenter 镜像（关键！jcenter 已停止维护）
        // maven { url = uri("https://maven.aliyun.com/repository/jcenter") }
    }
}

// 下面的构建目录配置保持不变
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