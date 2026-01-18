<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\FishProduct;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class AdminProductController extends Controller
{
    public function index()
    {
        return response()->json([
            'items' => FishProduct::all() // Tetap gunakan key 'items' agar data muncul di Dashboard
        ]);
    }

    public function store(Request $request)
    {
        // PERBAIKAN: Gunakan key 'image' agar sinkron dengan AdminProductService di Flutter
        $request->validate([
            'name'  => 'required|string',
            'price' => 'required|numeric',
            'stock' => 'required|integer',
            'image' => 'nullable|image|mimes:jpeg,png,jpg,JPG,PNG|max:5120',
        ]);

        $imageName = null;

        if ($request->hasFile('image')) {
            // Simpan file ke folder storage/app/public/products
            $path = $request->file('image')->store('products', 'public');
            $imageName = basename($path);
        }

        // Simpan data lengkap ke database
        $product = FishProduct::create([
            'name'      => $request->name,
            'price'     => $request->price,
            'stock'     => $request->stock,
            'image_url' => $imageName, // Nama file disimpan ke kolom image_url
        ]);

        return response()->json($product, 201);
    }

    public function update(Request $request, $id)
    {
        $product = FishProduct::findOrFail($id);

        $request->validate([
            'name'  => 'required|string',
            'price' => 'required|numeric',
            'stock' => 'required|integer',
            'image' => 'nullable|image|mimes:jpeg,png,jpg,JPG,PNG|max:2048',
        ]);

        $data = [
            'name'  => $request->name,
            'price' => $request->price,
            'stock' => $request->stock,
        ];

        if ($request->hasFile('image')) {
            // Hapus gambar lama agar tidak memenuhi storage
            if ($product->image_url) {
                Storage::disk('public')->delete('products/' . $product->image_url);
            }
            // Simpan gambar baru
            $path = $request->file('image')->store('products', 'public');
            $data['image_url'] = basename($path);
        }

        $product->update($data);

        return response()->json($product);
    }

    public function destroy($id)
    {
        $product = FishProduct::find($id);

        if (!$product) {
            return response()->json(['message' => 'Not found'], 404);
        }

        if ($product->image_url) {
            // Menghapus file fisik dari storage
            Storage::disk('public')->delete('products/' . $product->image_url);
        }

        $product->delete();

        return response()->json(['message' => 'Deleted']);
    }
}
