<?php

namespace App\Http\Controllers;

use App\Models\Order;
use App\Models\OrderItem;
use App\Models\FishProduct;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class OrderController extends Controller
{
    // ===============================
    // ADMIN: GET ALL ORDERS
    // ===============================
    public function index()
    {
        $orders = Order::with('items.product', 'user')->get();
        return response()->json($orders);
    }

    // ===============================
    // USER: CHECKOUT
    // ===============================
    public function store(Request $request)
    {
        $request->validate([
            'items' => 'required|array|min:1',
            'items.*.product_id' => 'required|exists:fish_products,id',
            'items.*.qty' => 'required|integer|min:1',
        ]);

        return DB::transaction(function () use ($request) {

            $user = $request->user();

            $order = Order::create([
                'user_id' => $user->id,
                'subtotal' => 0,
                'shipping' => 0,
                'admin_fee' => 0,
                'total' => 0,
                'status' => 'created',
            ]);

            $total = 0;

            foreach ($request->items as $item) {

                $product = FishProduct::lockForUpdate()
                    ->find($item['product_id']);

                if ($product->stock < $item['qty']) {
                    abort(400, 'Stok tidak mencukupi');
                }

                // Kurangi stok
                $product->stock -= $item['qty'];
                $product->save();

                $lineTotal = $product->price * $item['qty'];
                $total += $lineTotal;

                OrderItem::create([
                    'order_id' => $order->id,
                    'product_id' => $product->id,
                    'price' => $product->price,
                    'qty' => $item['qty'],
                    'line_total' => $lineTotal,
                ]);
            }

            $order->update([
                'subtotal' => $total,
                'total' => $total,
            ]);

            return response()->json([
                'message' => 'Order berhasil dibuat',
                'order_id' => $order->id,
            ], 200);
        });
    }

    // ===============================
    // USER: GET MY ORDERS
    // ===============================
    public function myOrders(Request $request)
    {
        $orders = Order::with('items.product')
            ->where('user_id', $request->user()->id)
            ->latest()
            ->get();

        return response()->json($orders, 200);
    }
}
