# Fix all broken imports in the tele_care project
# Maps old relative/package paths to new feature-first package paths

$projectDir = "d:\Projects\tele_care\lib"

# Get all .dart files
$dartFiles = Get-ChildItem -Path $projectDir -Filter *.dart -Recurse

# Define replacement patterns (regex pattern -> replacement string)
$replacements = @(
    # === AUTH CUBIT ===
    @{ Pattern = "import\s+'[^']*cubits/auth_cubit/auth_cubit\.dart';"
       Replace = "import 'package:tele_care/features/auth/presentation/cubit/auth_cubit.dart';" },
    @{ Pattern = "import\s+'[^']*cubits/auth_cubit/auth_state\.dart';"
       Replace = "import 'package:tele_care/features/auth/presentation/cubit/auth_state.dart';" },

    # === DOCTOR CUBIT (old relative) ===
    @{ Pattern = "import\s+'[^']*cubits/doctor_cubit/doctor_cubit\.dart';"
       Replace = "import 'package:tele_care/features/doctor/presentation/cubit/doctor_cubit.dart';" },
    @{ Pattern = "import\s+'[^']*cubits/doctor_cubit/doctor_state\.dart';"
       Replace = "import 'package:tele_care/features/doctor/presentation/cubit/doctor_state.dart';" },

    # === DOCTOR CUBIT (wrong package path - was in patient, now in doctor) ===
    @{ Pattern = "import\s+'package:tele_care/features/patient/presentation/cubit/doctor_cubit\.dart';"
       Replace = "import 'package:tele_care/features/doctor/presentation/cubit/doctor_cubit.dart';" },
    @{ Pattern = "import\s+'package:tele_care/features/patient/presentation/cubit/doctor_state\.dart';"
       Replace = "import 'package:tele_care/features/doctor/presentation/cubit/doctor_state.dart';" },

    # === APPOINTMENT CUBIT (old relative) ===
    @{ Pattern = "import\s+'[^']*cubits/appointment_cubit/appointment_cubit\.dart';"
       Replace = "import 'package:tele_care/features/appointment/presentation/cubit/appointment_cubit.dart';" },
    @{ Pattern = "import\s+'[^']*cubits/appointment_cubit/appointment_state\.dart';"
       Replace = "import 'package:tele_care/features/appointment/presentation/cubit/appointment_state.dart';" },

    # === APPOINTMENT CUBIT (wrong package path - was in patient, now in appointment) ===
    @{ Pattern = "import\s+'package:tele_care/features/patient/presentation/cubit/appointment_cubit\.dart';"
       Replace = "import 'package:tele_care/features/appointment/presentation/cubit/appointment_cubit.dart';" },
    @{ Pattern = "import\s+'package:tele_care/features/patient/presentation/cubit/appointment_state\.dart';"
       Replace = "import 'package:tele_care/features/appointment/presentation/cubit/appointment_state.dart';" },

    # === CHAT CUBIT ===
    @{ Pattern = "import\s+'[^']*cubits/chat_cubit/chat_cubit\.dart';"
       Replace = "import 'package:tele_care/features/chat/presentation/cubit/chat_cubit.dart';" },
    @{ Pattern = "import\s+'[^']*cubits/chat_cubit/chat_state\.dart';"
       Replace = "import 'package:tele_care/features/chat/presentation/cubit/chat_state.dart';" },

    # === NOTIFICATION CUBIT ===
    @{ Pattern = "import\s+'[^']*cubits/notification_cubit/notification_cubit\.dart';"
       Replace = "import 'package:tele_care/features/notifications/presentation/cubit/notification_cubit.dart';" },

    # === SUPPORT SCREEN CUBIT ===
    @{ Pattern = "import\s+'[^']*cubits/support_screen_cubit/support_screen_cubit\.dart';"
       Replace = "import 'package:tele_care/features/support/presentation/cubit/support_screen_cubit.dart';" },
    @{ Pattern = "import\s+'[^']*cubits/support_screen_cubit/support_screen_state\.dart';"
       Replace = "import 'package:tele_care/features/support/presentation/cubit/support_screen_state.dart';" },

    # === SUPPORT CUBIT ===
    @{ Pattern = "import\s+'[^']*cubits/support_cubit/support_cubit\.dart';"
       Replace = "import 'package:tele_care/features/support/presentation/cubit/support_cubit.dart';" },
    @{ Pattern = "import\s+'[^']*cubits/support_cubit/support_state\.dart';"
       Replace = "import 'package:tele_care/features/support/presentation/cubit/support_state.dart';" },

    # === PAYMENT CUBIT ===
    @{ Pattern = "import\s+'[^']*cubits/payment_cubit/payment_cubit\.dart';"
       Replace = "import 'package:tele_care/features/payment/presentation/cubit/payment_cubit.dart';" },
    @{ Pattern = "import\s+'[^']*cubits/payment_cubit/payment_state\.dart';"
       Replace = "import 'package:tele_care/features/payment/presentation/cubit/payment_state.dart';" },

    # === PROFILE CUBIT ===
    @{ Pattern = "import\s+'[^']*cubits/profile_cubit/profile_cubit\.dart';"
       Replace = "import 'package:tele_care/features/patient/presentation/cubit/profile_cubit.dart';" },
    @{ Pattern = "import\s+'[^']*cubits/profile_cubit/profile_state\.dart';"
       Replace = "import 'package:tele_care/features/patient/presentation/cubit/profile_state.dart';" },
    @{ Pattern = "import\s+'package:tele_care/cubits/profile_cubit/profile_cubit\.dart';"
       Replace = "import 'package:tele_care/features/patient/presentation/cubit/profile_cubit.dart';" },

    # === MEDICAL RECORD CUBIT ===
    @{ Pattern = "import\s+'[^']*cubits/medical_record_cubit/medical_record_cubit\.dart';"
       Replace = "import 'package:tele_care/features/clinical/presentation/cubit/medical_record_cubit.dart';" },
    @{ Pattern = "import\s+'[^']*cubits/medical_record_cubit/medical_record_state\.dart';"
       Replace = "import 'package:tele_care/features/clinical/presentation/cubit/medical_record_state.dart';" },

    # === AI TRIAGE CUBIT ===
    @{ Pattern = "import\s+'[^']*cubits/ai_triage_cubit/ai_triage_cubit\.dart';"
       Replace = "import 'package:tele_care/features/clinical/presentation/cubit/ai_triage_cubit.dart';" },
    @{ Pattern = "import\s+'[^']*cubits/ai_triage_cubit/ai_triage_state\.dart';"
       Replace = "import 'package:tele_care/features/clinical/presentation/cubit/ai_triage_state.dart';" },

    # === DOCTOR DETAIL CUBIT ===
    @{ Pattern = "import\s+'[^']*cubits/doctor_detail_cubit/doctor_detail_cubit\.dart';"
       Replace = "import 'package:tele_care/features/doctor/presentation/cubit/doctor_detail_cubit.dart';" },
    @{ Pattern = "import\s+'[^']*cubits/doctor_detail_cubit/doctor_detail_state\.dart';"
       Replace = "import 'package:tele_care/features/doctor/presentation/cubit/doctor_detail_state.dart';" },

    # === EDIT PATIENT PROFILE CUBIT ===
    @{ Pattern = "import\s+'[^']*cubits/edit_patient_profile_cubit/edit_patient_profile_cubit\.dart';"
       Replace = "import 'package:tele_care/features/patient/presentation/cubit/edit_patient_profile_cubit.dart';" },
    @{ Pattern = "import\s+'[^']*cubits/edit_patient_profile_cubit/edit_patient_profile_state\.dart';"
       Replace = "import 'package:tele_care/features/patient/presentation/cubit/edit_patient_profile_state.dart';" },

    # === HOME TAB CUBIT ===
    @{ Pattern = "import\s+'[^']*cubits/home_tab_cubit/home_tab_cubit\.dart';"
       Replace = "import 'package:tele_care/features/patient/presentation/cubit/home_tab_cubit.dart';" },
    @{ Pattern = "import\s+'[^']*cubits/home_tab_cubit/home_tab_state\.dart';"
       Replace = "import 'package:tele_care/features/patient/presentation/cubit/home_tab_state.dart';" },

    # === PATIENT HOME CUBIT ===
    @{ Pattern = "import\s+'[^']*cubits/patient_home_cubit/patient_home_cubit\.dart';"
       Replace = "import 'package:tele_care/features/patient/presentation/cubit/patient_home_cubit.dart';" },
    @{ Pattern = "import\s+'[^']*cubits/patient_home_cubit/patient_home_state\.dart';"
       Replace = "import 'package:tele_care/features/patient/presentation/cubit/patient_home_state.dart';" },

    # === PATIENT PROFILE CUBIT ===
    @{ Pattern = "import\s+'[^']*cubits/patient_profile_cubit/patient_profile_cubit\.dart';"
       Replace = "import 'package:tele_care/features/patient/presentation/cubit/patient_profile_cubit.dart';" },
    @{ Pattern = "import\s+'[^']*cubits/patient_profile_cubit/patient_profile_state\.dart';"
       Replace = "import 'package:tele_care/features/patient/presentation/cubit/patient_profile_state.dart';" },

    # === APPOINTMENTS TAB CUBIT ===
    @{ Pattern = "import\s+'[^']*cubits/appointments_tab_cubit/appointments_tab_cubit\.dart';"
       Replace = "import 'package:tele_care/features/appointment/presentation/cubit/appointments_tab_cubit.dart';" },
    @{ Pattern = "import\s+'[^']*cubits/appointments_tab_cubit/appointments_tab_state\.dart';"
       Replace = "import 'package:tele_care/features/appointment/presentation/cubit/appointments_tab_state.dart';" },

    # === OLD MODEL IMPORTS ===
    @{ Pattern = "import\s+'[^']*models/doctor\.dart';\s*$"
       Replace = "import 'package:tele_care/features/doctor/data/models/doctor.dart';" },
    @{ Pattern = "import\s+'[^']*models/appointment\.dart';\s*$"
       Replace = "import 'package:tele_care/features/appointment/data/models/appointment.dart';" },
    @{ Pattern = "import\s+'[^']*models/app_user\.dart';\s*$"
       Replace = "import 'package:tele_care/features/auth/data/models/app_user.dart';" },
    @{ Pattern = "import\s+'[^']*models/chat_model\.dart';\s*$"
       Replace = "import 'package:tele_care/features/chat/data/models/chat_model.dart';" },
    @{ Pattern = "import\s+'[^']*models/notification_model\.dart';\s*$"
       Replace = "import 'package:tele_care/features/notifications/data/models/notification_model.dart';" },
    @{ Pattern = "import\s+'[^']*models/review_model\.dart';\s*$"
       Replace = "import 'package:tele_care/features/reviews/data/models/review_model.dart';" },
    @{ Pattern = "import\s+'[^']*models/medical_record_model\.dart';\s*$"
       Replace = "import 'package:tele_care/features/clinical/data/models/medical_record_model.dart';" },
    @{ Pattern = "import\s+'[^']*models/ticket_model\.dart';\s*$"
       Replace = "import 'package:tele_care/features/support/data/models/ticket_model.dart';" },
    @{ Pattern = "import\s+'[^']*models/announcement\.dart';\s*$"
       Replace = "import 'package:tele_care/features/announcements/data/models/announcement.dart';" },

    # === OLD REPOSITORY IMPORTS (relative) ===
    @{ Pattern = "import\s+'[^']*repositories/auth_repository\.dart';\s*$"
       Replace = "import 'package:tele_care/features/auth/data/repositories/auth_repository.dart';" },
    @{ Pattern = "import\s+'[^']*repositories/doctor_repository\.dart';\s*$"
       Replace = "import 'package:tele_care/features/doctor/data/repositories/doctor_repository.dart';" },
    @{ Pattern = "import\s+'[^']*repositories/appointment_repository\.dart';\s*$"
       Replace = "import 'package:tele_care/features/appointment/data/repositories/appointment_repository.dart';" },
    @{ Pattern = "import\s+'[^']*repositories/chat_repository\.dart';\s*$"
       Replace = "import 'package:tele_care/features/chat/data/repositories/chat_repository.dart';" }
)

$totalChanges = 0

foreach ($file in $dartFiles) {
    $content = Get-Content -Path $file.FullName -Raw -ErrorAction SilentlyContinue
    if (-not $content) { continue }
    
    $originalContent = $content
    $changed = $false
    
    foreach ($r in $replacements) {
        if ($content -match $r.Pattern) {
            $content = $content -replace $r.Pattern, $r.Replace
            $changed = $true
        }
    }
    
    if ($changed) {
        Set-Content -Path $file.FullName -Value $content -NoNewline
        $relativePath = $file.FullName.Replace("d:\Projects\tele_care\", "")
        Write-Host "FIXED: $relativePath"
        $totalChanges++
    }
}

Write-Host "`n=== Total files fixed: $totalChanges ==="
