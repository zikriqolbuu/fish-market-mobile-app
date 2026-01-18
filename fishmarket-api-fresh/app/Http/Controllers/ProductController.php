<?php

namespace App\Http\Controllers;

use App\Models\FishProduct;

class ProductController extends Controller
{
    public function index()
    {
        return response()->json([
            'items' => FishProduct::all()
        ]);
    }
}
