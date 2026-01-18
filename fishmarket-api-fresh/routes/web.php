<?php

use Illuminate\Support\Facades\Route;
use App\Models\User;
use Illuminate\Support\Facades\Hash;

Route::get('/', function () {
    return view('welcome');
});

Route::get('/test-login-direct', function () {
    $user = User::where('email', 'admin@fishmarket.test')->first();

    if (!$user) {
        return 'USER TIDAK ADA';
    }

    if (!Hash::check('admin12345', $user->password)) {
        return 'PASSWORD SALAH';
    }

    return response()->json([
        'token' => 'dummy-token',
        'user' => [
            'id' => $user->id,
            'email' => $user->email,
            'role' => $user->role,
        ]
    ]);
});
