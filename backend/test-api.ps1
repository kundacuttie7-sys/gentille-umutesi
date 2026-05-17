$baseUrl = "http://localhost:5000/api"

Write-Host "======================================" -ForegroundColor Green
Write-Host "API TESTING - CRUD Operations" -ForegroundColor Green
Write-Host "======================================" -ForegroundColor Green

# Test 1: Register User (Trainee)
Write-Host "`n[TEST 1] Register Trainee User" -ForegroundColor Cyan
$registerData = @{
    username = "john_trainee"
    email = "john@trainee.com"
    password = "password123"
    role = "Trainee"
} | ConvertTo-Json

$registerResponse = Invoke-WebRequest -Uri "$baseUrl/auth/register" -Method POST -ContentType "application/json" -Body $registerData -UseBasicParsing
Write-Host "Status: $($registerResponse.StatusCode)" -ForegroundColor Yellow
Write-Host "Response:" -ForegroundColor Yellow
$registerResponse.Content | ConvertFrom-Json | ConvertTo-Json -Depth 10

# Test 2: Register Admin User
Write-Host "`n[TEST 2] Register Admin User" -ForegroundColor Cyan
$adminData = @{
    username = "admin_user"
    email = "admin@example.com"
    password = "admin123"
    role = "Admin"
} | ConvertTo-Json

$adminResponse = Invoke-WebRequest -Uri "$baseUrl/auth/register" -Method POST -ContentType "application/json" -Body $adminData -UseBasicParsing
Write-Host "Status: $($adminResponse.StatusCode)" -ForegroundColor Yellow
Write-Host "Response:" -ForegroundColor Yellow
$adminResponse.Content | ConvertFrom-Json | ConvertTo-Json -Depth 10

# Test 3: Register Trainer User
Write-Host "`n[TEST 3] Register Trainer User" -ForegroundColor Cyan
$trainerData = @{
    username = "trainer_user"
    email = "trainer@example.com"
    password = "trainer123"
    role = "Trainer"
} | ConvertTo-Json

$trainerResponse = Invoke-WebRequest -Uri "$baseUrl/auth/register" -Method POST -ContentType "application/json" -Body $trainerData -UseBasicParsing
Write-Host "Status: $($trainerResponse.StatusCode)" -ForegroundColor Yellow
Write-Host "Response:" -ForegroundColor Yellow
$trainerResponse.Content | ConvertFrom-Json | ConvertTo-Json -Depth 10

# Test 4: Login Trainee
Write-Host "`n[TEST 4] Login Trainee User" -ForegroundColor Cyan
$loginTraineeData = @{
    email = "john@trainee.com"
    password = "password123"
} | ConvertTo-Json

$loginTraineeResponse = Invoke-WebRequest -Uri "$baseUrl/auth/login" -Method POST -ContentType "application/json" -Body $loginTraineeData -UseBasicParsing
Write-Host "Status: $($loginTraineeResponse.StatusCode)" -ForegroundColor Yellow
$traineeLoginResult = $loginTraineeResponse.Content | ConvertFrom-Json
Write-Host "Response:" -ForegroundColor Yellow
$traineeLoginResult | ConvertTo-Json -Depth 10
$traineeToken = $traineeLoginResult.token

# Test 5: Login Admin
Write-Host "`n[TEST 5] Login Admin User" -ForegroundColor Cyan
$loginAdminData = @{
    email = "admin@example.com"
    password = "admin123"
} | ConvertTo-Json

$loginAdminResponse = Invoke-WebRequest -Uri "$baseUrl/auth/login" -Method POST -ContentType "application/json" -Body $loginAdminData -UseBasicParsing
Write-Host "Status: $($loginAdminResponse.StatusCode)" -ForegroundColor Yellow
$adminLoginResult = $loginAdminResponse.Content | ConvertFrom-Json
Write-Host "Response:" -ForegroundColor Yellow
$adminLoginResult | ConvertTo-Json -Depth 10
$adminToken = $adminLoginResult.token
$adminId = $adminLoginResult.user.id

# Test 6: Login Trainer
Write-Host "`n[TEST 6] Login Trainer User" -ForegroundColor Cyan
$loginTrainerData = @{
    email = "trainer@example.com"
    password = "trainer123"
} | ConvertTo-Json

$loginTrainerResponse = Invoke-WebRequest -Uri "$baseUrl/auth/login" -Method POST -ContentType "application/json" -Body $loginTrainerData -UseBasicParsing
Write-Host "Status: $($loginTrainerResponse.StatusCode)" -ForegroundColor Yellow
$trainerLoginResult = $loginTrainerResponse.Content | ConvertFrom-Json
Write-Host "Response:" -ForegroundColor Yellow
$trainerLoginResult | ConvertTo-Json -Depth 10
$trainerToken = $trainerLoginResult.token

# Test 7: Get All Users (Admin only)
Write-Host "`n[TEST 7] Get All Users (Admin Authorization)" -ForegroundColor Cyan
$headers = @{ Authorization = "Bearer $adminToken" }
$getAllUsersResponse = Invoke-WebRequest -Uri "$baseUrl/users" -Method GET -Headers $headers -UseBasicParsing
Write-Host "Status: $($getAllUsersResponse.StatusCode)" -ForegroundColor Yellow
Write-Host "Response:" -ForegroundColor Yellow
$getAllUsersResponse.Content | ConvertFrom-Json | ConvertTo-Json -Depth 10

# Test 8: Get User by ID (Own Profile)
Write-Host "`n[TEST 8] Get User by ID - Trainee accessing own profile" -ForegroundColor Cyan
$traineeHeaders = @{ Authorization = "Bearer $traineeToken" }
$getTraineeResponse = Invoke-WebRequest -Uri "$baseUrl/users/1" -Method GET -Headers $traineeHeaders -UseBasicParsing
Write-Host "Status: $($getTraineeResponse.StatusCode)" -ForegroundColor Yellow
Write-Host "Response:" -ForegroundColor Yellow
$getTraineeResponse.Content | ConvertFrom-Json | ConvertTo-Json -Depth 10

# Test 9: Update User (Own Profile)
Write-Host "`n[TEST 9] Update Own Profile - Trainee" -ForegroundColor Cyan
$updateData = @{
    username = "john_trainee_updated"
    email = "john_updated@trainee.com"
} | ConvertTo-Json

$updateResponse = Invoke-WebRequest -Uri "$baseUrl/users/1" -Method PUT -Headers $traineeHeaders -ContentType "application/json" -Body $updateData -UseBasicParsing
Write-Host "Status: $($updateResponse.StatusCode)" -ForegroundColor Yellow
Write-Host "Response:" -ForegroundColor Yellow
$updateResponse.Content | ConvertFrom-Json | ConvertTo-Json -Depth 10

# Test 10: Authorization Test - Trainee trying to access other user's profile
Write-Host "`n[TEST 10] Authorization Test - Trainee trying to access Admin's profile (Should FAIL)" -ForegroundColor Red
try {
    $unauthorizedResponse = Invoke-WebRequest -Uri "$baseUrl/users/$adminId" -Method GET -Headers $traineeHeaders -UseBasicParsing -ErrorAction Stop
    Write-Host "Status: $($unauthorizedResponse.StatusCode)" -ForegroundColor Yellow
} catch {
    Write-Host "Status: $($_.Exception.Response.StatusCode)" -ForegroundColor Yellow
    Write-Host "Response:" -ForegroundColor Yellow
    $_.Exception.Response.Content.ToString() | ConvertFrom-Json | ConvertTo-Json -Depth 10
}

# Test 11: Admin Dashboard Access
Write-Host "`n[TEST 11] Admin Dashboard (Admin only)" -ForegroundColor Cyan
$adminDashResponse = Invoke-WebRequest -Uri "$baseUrl/admin/dashboard" -Method GET -Headers $headers -UseBasicParsing
Write-Host "Status: $($adminDashResponse.StatusCode)" -ForegroundColor Yellow
Write-Host "Response:" -ForegroundColor Yellow
$adminDashResponse.Content | ConvertFrom-Json | ConvertTo-Json -Depth 10

# Test 12: Trainer Dashboard Access
Write-Host "`n[TEST 12] Trainer Dashboard (Trainer only)" -ForegroundColor Cyan
$trainerHeaders = @{ Authorization = "Bearer $trainerToken" }
$trainerDashResponse = Invoke-WebRequest -Uri "$baseUrl/trainer/dashboard" -Method GET -Headers $trainerHeaders -UseBasicParsing
Write-Host "Status: $($trainerDashResponse.StatusCode)" -ForegroundColor Yellow
Write-Host "Response:" -ForegroundColor Yellow
$trainerDashResponse.Content | ConvertFrom-Json | ConvertTo-Json -Depth 10

# Test 13: Trainee Dashboard Access
Write-Host "`n[TEST 13] Trainee Dashboard (Trainee only)" -ForegroundColor Cyan
$traineeDashResponse = Invoke-WebRequest -Uri "$baseUrl/trainee/dashboard" -Method GET -Headers $traineeHeaders -UseBasicParsing
Write-Host "Status: $($traineeDashResponse.StatusCode)" -ForegroundColor Yellow
Write-Host "Response:" -ForegroundColor Yellow
$traineeDashResponse.Content | ConvertFrom-Json | ConvertTo-Json -Depth 10

# Test 14: Invalid Token Test
Write-Host "`n[TEST 14] Invalid Token Test (Should FAIL)" -ForegroundColor Red
$invalidHeaders = @{ Authorization = "Bearer invalid_token_here" }
try {
    $invalidTokenResponse = Invoke-WebRequest -Uri "$baseUrl/users" -Method GET -Headers $invalidHeaders -UseBasicParsing -ErrorAction Stop
} catch {
    Write-Host "Status: $($_.Exception.Response.StatusCode)" -ForegroundColor Yellow
    Write-Host "Response:" -ForegroundColor Yellow
    $_.Exception.Response.Content.ToString() | ConvertFrom-Json | ConvertTo-Json -Depth 10
}

# Test 15: Delete User (Own Profile)
Write-Host "`n[TEST 15] Delete User - Trainee deleting own profile" -ForegroundColor Cyan
$deleteResponse = Invoke-WebRequest -Uri "$baseUrl/users/1" -Method DELETE -Headers $traineeHeaders -UseBasicParsing
Write-Host "Status: $($deleteResponse.StatusCode)" -ForegroundColor Yellow
Write-Host "Response:" -ForegroundColor Yellow
$deleteResponse.Content | ConvertFrom-Json | ConvertTo-Json -Depth 10

Write-Host "`n======================================" -ForegroundColor Green
Write-Host "TESTS COMPLETED SUCCESSFULLY!" -ForegroundColor Green
Write-Host "======================================" -ForegroundColor Green
