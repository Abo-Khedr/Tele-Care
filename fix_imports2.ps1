# Fix remaining broken imports - Phase 2
# Handles relative imports inside cubit files and remaining model/usecase paths

$projectDir = "d:\Projects\tele_care\lib"
$totalChanges = 0

# === Fix specific files with known broken relative imports ===

# 1. home_tab_cubit.dart
$file = "$projectDir\features\patient\presentation\cubit\home_tab_cubit.dart"
if (Test-Path $file) {
    $content = Get-Content $file -Raw
    $content = $content -replace "import '../doctor_cubit/doctor_cubit\.dart';", "import 'package:tele_care/features/doctor/presentation/cubit/doctor_cubit.dart';"
    $content = $content -replace "import '../doctor_cubit/doctor_state\.dart' as doc_state;", "import 'package:tele_care/features/doctor/presentation/cubit/doctor_state.dart' as doc_state;"
    $content = $content -replace "import '../appointment_cubit/appointment_cubit\.dart';", "import 'package:tele_care/features/appointment/presentation/cubit/appointment_cubit.dart';"
    $content = $content -replace "import '../appointment_cubit/appointment_state\.dart' as appt_state;", "import 'package:tele_care/features/appointment/presentation/cubit/appointment_state.dart' as appt_state;"
    $content = $content -replace "import '../notification_cubit/notification_cubit\.dart';", "import 'package:tele_care/features/notifications/presentation/cubit/notification_cubit.dart';"
    $content = $content -replace "import '../auth_cubit/auth_cubit\.dart';", "import 'package:tele_care/features/auth/presentation/cubit/auth_cubit.dart';"
    $content = $content -replace "import '../../models/doctor\.dart';", "import 'package:tele_care/features/doctor/data/models/doctor.dart';"
    Set-Content $file -Value $content -NoNewline
    Write-Host "FIXED: home_tab_cubit.dart"
    $totalChanges++
}

# 2. patient_home_cubit.dart
$file = "$projectDir\features\patient\presentation\cubit\patient_home_cubit.dart"
if (Test-Path $file) {
    $content = Get-Content $file -Raw
    $content = $content -replace "import '../appointment_cubit/appointment_cubit\.dart';", "import 'package:tele_care/features/appointment/presentation/cubit/appointment_cubit.dart';"
    $content = $content -replace "import '../auth_cubit/auth_cubit\.dart';", "import 'package:tele_care/features/auth/presentation/cubit/auth_cubit.dart';"
    $content = $content -replace "import '../notification_cubit/notification_cubit\.dart';", "import 'package:tele_care/features/notifications/presentation/cubit/notification_cubit.dart';"
    Set-Content $file -Value $content -NoNewline
    Write-Host "FIXED: patient_home_cubit.dart"
    $totalChanges++
}

# 3. profile_cubit.dart
$file = "$projectDir\features\patient\presentation\cubit\profile_cubit.dart"
if (Test-Path $file) {
    $content = Get-Content $file -Raw
    $content = $content -replace "import '../../services/profile_service\.dart';", "import 'package:tele_care/services/profile_service.dart';"
    Set-Content $file -Value $content -NoNewline
    Write-Host "FIXED: profile_cubit.dart"
    $totalChanges++
}

# 4. patient_profile_cubit.dart
$file = "$projectDir\features\patient\presentation\cubit\patient_profile_cubit.dart"
if (Test-Path $file) {
    $content = Get-Content $file -Raw
    $content = $content -replace "import '../../features/patient/domain/usecases/get_current_user_usecase\.dart';", "import 'package:tele_care/features/patient/domain/usecases/get_current_user_usecase.dart';"
    $content = $content -replace "import '../../features/patient/domain/usecases/load_user_profile_usecase\.dart';", "import 'package:tele_care/features/patient/domain/usecases/load_user_profile_usecase.dart';"
    $content = $content -replace "import '../../features/patient/domain/usecases/sign_out_usecase\.dart';", "import 'package:tele_care/features/patient/domain/usecases/sign_out_usecase.dart';"
    Set-Content $file -Value $content -NoNewline
    Write-Host "FIXED: patient_profile_cubit.dart"
    $totalChanges++
}

# 5. edit_patient_profile_cubit.dart
$file = "$projectDir\features\patient\presentation\cubit\edit_patient_profile_cubit.dart"
if (Test-Path $file) {
    $content = Get-Content $file -Raw
    $content = $content -replace "import '../../features/patient/domain/usecases/update_user_profile_usecase\.dart';", "import 'package:tele_care/features/patient/domain/usecases/update_user_profile_usecase.dart';"
    $content = $content -replace "import '../../features/patient/domain/models/update_profile_request\.dart';", "import 'package:tele_care/features/patient/domain/models/update_profile_request.dart';"
    Set-Content $file -Value $content -NoNewline
    Write-Host "FIXED: edit_patient_profile_cubit.dart"
    $totalChanges++
}

# 6. patient_home_screen.dart
$file = "$projectDir\features\patient\presentation\screens\patient_home_screen.dart"
if (Test-Path $file) {
    $content = Get-Content $file -Raw
    $content = $content -replace "import '../cubit/appointment_cubit\.dart';", "import 'package:tele_care/features/appointment/presentation/cubit/appointment_cubit.dart';"
    $content = $content -replace "import '../../auth/presentation/cubit/auth_cubit\.dart';", "import 'package:tele_care/features/auth/presentation/cubit/auth_cubit.dart';"
    Set-Content $file -Value $content -NoNewline
    Write-Host "FIXED: patient_home_screen.dart"
    $totalChanges++
}

# 7. patient_profile_screen.dart
$file = "$projectDir\features\patient\presentation\screens\patient_profile_screen.dart"
if (Test-Path $file) {
    $content = Get-Content $file -Raw
    $content = $content -replace "import '../../presentation/cubit/auth_cubit\.dart';", "import 'package:tele_care/features/auth/presentation/cubit/auth_cubit.dart';"
    $content = $content -replace "import '../../presentation/cubit/auth_state\.dart';", "import 'package:tele_care/features/auth/presentation/cubit/auth_state.dart';"
    Set-Content $file -Value $content -NoNewline
    Write-Host "FIXED: patient_profile_screen.dart"
    $totalChanges++
}

# 8. support_screen_cubit.dart
$file = "$projectDir\features\support\presentation\cubit\support_screen_cubit.dart"
if (Test-Path $file) {
    $content = Get-Content $file -Raw
    $content = $content -replace "import '../../features/patient/domain/usecases/create_ticket_usecase\.dart';", "import 'package:tele_care/features/patient/domain/usecases/create_ticket_usecase.dart';"
    $content = $content -replace "import '../../features/patient/domain/usecases/get_current_user_usecase\.dart';", "import 'package:tele_care/features/patient/domain/usecases/get_current_user_usecase.dart';"
    $content = $content -replace "import '../../features/patient/domain/usecases/load_user_tickets_usecase\.dart';", "import 'package:tele_care/features/patient/domain/usecases/load_user_tickets_usecase.dart';"
    Set-Content $file -Value $content -NoNewline
    Write-Host "FIXED: support_screen_cubit.dart"
    $totalChanges++
}

# 9. payment_cubit.dart
$file = "$projectDir\features\payment\presentation\cubit\payment_cubit.dart"
if (Test-Path $file) {
    $content = Get-Content $file -Raw
    $content = $content -replace "import '../../services/paymob_service\.dart';", "import 'package:tele_care/services/paymob_service.dart';"
    $content = $content -replace "import '../../features/payment/domain/usecases/start_payment_usecase\.dart';", "import 'package:tele_care/features/payment/domain/usecases/start_payment_usecase.dart';"
    $content = $content -replace "import '../../features/payment/domain/usecases/confirm_payment_usecase\.dart';", "import 'package:tele_care/features/payment/domain/usecases/confirm_payment_usecase.dart';"
    $content = $content -replace "import '../../features/payment/domain/usecases/parse_payment_callback_usecase\.dart';", "import 'package:tele_care/features/payment/domain/usecases/parse_payment_callback_usecase.dart';"
    Set-Content $file -Value $content -NoNewline
    Write-Host "FIXED: payment_cubit.dart"
    $totalChanges++
}

# 10. doctor_detail_screen.dart (old model path)
$file = "$projectDir\features\patient\presentation\screens\doctor_detail_screen.dart"
if (Test-Path $file) {
    $content = Get-Content $file -Raw
    $content = $content -replace "import '../../../../models/doctor\.dart';", "import 'package:tele_care/features/doctor/data/models/doctor.dart';"
    Set-Content $file -Value $content -NoNewline
    Write-Host "FIXED: doctor_detail_screen.dart"
    $totalChanges++
}

# 11. doctor_list_screen.dart (old model path)
$file = "$projectDir\features\patient\presentation\screens\doctor_list_screen.dart"
if (Test-Path $file) {
    $content = Get-Content $file -Raw
    $content = $content -replace "import '../../../../models/doctor\.dart';", "import 'package:tele_care/features/doctor/data/models/doctor.dart';"
    Set-Content $file -Value $content -NoNewline
    Write-Host "FIXED: doctor_list_screen.dart"
    $totalChanges++
}

# 12. doctor_list_card.dart (old model path)
$file = "$projectDir\features\patient\presentation\widgets\doctor_list_card.dart"
if (Test-Path $file) {
    $content = Get-Content $file -Raw
    $content = $content -replace "import '../../../../models/doctor\.dart';", "import 'package:tele_care/features/doctor/data/models/doctor.dart';"
    Set-Content $file -Value $content -NoNewline
    Write-Host "FIXED: doctor_list_card.dart"
    $totalChanges++
}

# 13. doctor_mapper.dart (old model path)
$file = "$projectDir\features\patient\presentation\mappers\doctor_mapper.dart"
if (Test-Path $file) {
    $content = Get-Content $file -Raw
    $content = $content -replace "import '../../../../models/doctor\.dart';", "import 'package:tele_care/features/doctor/data/models/doctor.dart';"
    Set-Content $file -Value $content -NoNewline
    Write-Host "FIXED: doctor_mapper.dart"
    $totalChanges++
}

# 14. Also scan for any remaining ../../../../models/ or ../../../../../models/ patterns
$dartFiles = Get-ChildItem -Path $projectDir -Filter *.dart -Recurse
foreach ($f in $dartFiles) {
    $content = Get-Content $f.FullName -Raw -ErrorAction SilentlyContinue
    if (-not $content) { continue }
    $original = $content
    
    # Fix any remaining old relative model paths
    $content = $content -replace "import\s+'[^']*[/\\]models/doctor\.dart';", "import 'package:tele_care/features/doctor/data/models/doctor.dart';"
    
    if ($content -ne $original) {
        Set-Content $f.FullName -Value $content -NoNewline
        $rel = $f.FullName.Replace("d:\Projects\tele_care\", "")
        Write-Host "FIXED (scan): $rel"
        $totalChanges++
    }
}

Write-Host "`n=== Phase 2: Total files fixed: $totalChanges ==="
