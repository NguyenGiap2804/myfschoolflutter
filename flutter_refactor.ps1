$rootPath = "d:\FULearning\Spring Semester 2026 (8)\PRM393\myfschools\lib"
$files = Get-ChildItem -Path $rootPath -Recurse -Filter *.dart

foreach ($file in $files) {
    $content = Get-Content $file.FullName -Raw
    
    # Update relative imports
    # Since we moved things many levels deep, we need to be careful.
    # Actually, it's easier to use 'package:myfschools/...' imports if they were used.
    # But if they used '../', it's messy.
    
    # I'll try to replace common patterns.
    $content = $content -replace "import '../models/", "import 'package:myfschools/domain/entities/"
    $content = $content -replace "import 'models/", "import 'package:myfschools/domain/entities/"
    
    $content = $content -replace "import '../controllers/", "import 'package:myfschools/data/datasources/"
    $content = $content -replace "import 'controllers/", "import 'package:myfschools/data/datasources/"
    
    $content = $content -replace "import '../services/", "import 'package:myfschools/data/datasources/"
    $content = $content -replace "import 'services/", "import 'package:myfschools/data/datasources/"
    
    $content = $content -replace "import '../widgets/", "import 'package:myfschools/presentation/widgets/"
    $content = $content -replace "import 'widgets/", "import 'package:myfschools/presentation/widgets/"
    
    $content = $content -replace "import '../screens/", "import 'package:myfschools/presentation/pages/"
    $content = $content -replace "import 'screens/", "import 'package:myfschools/presentation/pages/"
    
    $content = $content -replace "import '../theme/", "import 'package:myfschools/core/theme/"
    $content = $content -replace "import 'theme/", "import 'package:myfschools/core/theme/"

    Set-Content -Path $file.FullName -Value $content -NoNewline
}
Write-Output "Flutter Refactoring complete."
