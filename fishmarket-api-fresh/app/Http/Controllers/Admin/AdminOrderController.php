<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\FishProduct;
use Illuminate\Http\Request;

class AdminProductController extends Controller
{
    public function store(Request $request)
    {
        $request->validate([
            'name'  => 'required',
            'price' => 'required|numeric',
            'stock' => 'required|numeric',
            'image' => 'nullable|image|max:2048',
        ]);

        // ✅ INI BAGIAN PALING PENTING
        if ($request->hasFile('image')) {
            $path = $request->file('image')->store('products', 'public');
            $imageName = basename($path);
        } else {
            $imageName = null;
        }

        FishProduct::create([
            'name'      => $request->name,
            'price'     => $request->price,
            'stock'     => $request->stock,
            'image_url' => $imageName,
        ]);

        return response()->json(['message' => 'Produk berhasil ditambahkan']);
    }
}
