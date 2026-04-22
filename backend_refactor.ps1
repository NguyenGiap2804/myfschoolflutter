$rootPath = "d:\FULearning\Spring Semester 2026 (8)\PRM393\GradeWebApp\src\main\java\com\school"
$files = Get-ChildItem -Path $rootPath -Recurse -Filter *.java

foreach ($file in $files) {
    $content = Get-Content $file.FullName -Raw
    $content = $content -replace "package com.school.model;", "package com.school.domain.entity;"
    $content = $content -replace "package com.school.dao;", "package com.school.infrastructure.persistence;"
    $content = $content -replace "package com.school.controller;", "package com.school.infrastructure.web;"
    
    $content = $content -replace "import com.school.model.", "import com.school.domain.entity."
    $content = $content -replace "import com.school.dao.", "import com.school.infrastructure.persistence."
    $content = $content -replace "import com.school.controller.", "import com.school.infrastructure.web."
    
    Set-Content -Path $file.FullName -Value $content -NoNewline
}
Write-Output "Refactoring complete."
