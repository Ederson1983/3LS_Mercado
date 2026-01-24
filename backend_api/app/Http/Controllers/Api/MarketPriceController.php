<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\MarketProduct;
use Illuminate\Http\Request;

class MarketPriceController extends Controller
{
    public function index(Request $request, int $marketId)
    {
        $data = MarketProduct::where('user_id', $request->user()->id)
            ->where('market_id', $marketId)
            ->with('product:id,name,unit')
            ->orderBy('id', 'desc')
            ->get();

        return response()->json(['data' => $data]);
    }

    public function upsert(Request $request, int $marketId)
    {
        $data = $request->validate([
            'product_id' => ['required', 'integer'],
            'price' => ['required', 'numeric', 'min:0'],
        ]);

        $mp = MarketProduct::updateOrCreate(
            [
                'user_id' => $request->user()->id,
                'market_id' => $marketId,
                'product_id' => $data['product_id'],
            ],
            [
                'price' => $data['price'],
            ]
        );

        return response()->json(['data' => $mp]);
    }
}
