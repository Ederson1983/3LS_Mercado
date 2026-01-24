<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Purchase;
use App\Models\PurchaseItem;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class PurchaseController extends Controller
{
    public function store(Request $request)
    {
        $data = $request->validate([
            'market_id' => ['required','integer'],
            'purchased_at' => ['required','date'],
            'items' => ['required','array','min:1'],
            'items.*.product_id' => ['required','integer'],
            'items.*.quantity' => ['required','numeric','min:0.001'],
            'items.*.unit_price' => ['required','numeric','min:0'],
        ]);

        $userId = $request->user()->id;

        $purchase = DB::transaction(function () use ($data, $userId) {
            $purchase = Purchase::create([
                'user_id' => $userId,
                'market_id' => $data['market_id'],
                'purchased_at' => $data['purchased_at'],
                'total' => 0,
            ]);

            $total = 0;

            foreach ($data['items'] as $it) {
                $subtotal = round($it['quantity'] * $it['unit_price'], 2);
                $total += $subtotal;

                PurchaseItem::create([
                    'purchase_id' => $purchase->id,
                    'product_id' => $it['product_id'],
                    'quantity' => $it['quantity'],
                    'unit_price' => $it['unit_price'],
                    'subtotal' => $subtotal,
                ]);
            }

            $purchase->update(['total' => round($total, 2)]);
            return $purchase;
        });

        return response()->json(['data' => $purchase], 201);
    }
}
