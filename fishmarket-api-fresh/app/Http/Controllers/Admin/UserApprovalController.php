<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\User;

class UserApprovalController extends Controller
{
    public function pending()
    {
        return response()->json([
            'items' => User::where('role', 'client')
                ->where('status', 'pending')
                ->orderByDesc('id')
                ->get()
        ]);
    }

    public function approve($id)
    {
        $user = User::findOrFail($id);
        $user->update(['status' => 'approved']);
        return response()->json(['message' => 'Approved']);
    }

    public function reject($id)
    {
        $user = User::findOrFail($id);
        $user->update(['status' => 'rejected']);
        return response()->json(['message' => 'Rejected']);
    }
}
