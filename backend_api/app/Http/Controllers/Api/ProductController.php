<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Product;
use Illuminate\Http\Request;

class ProductController extends Controller
{
    public function index(Request $request)
    {
        return response()->json([
            'data' => Product::where('user_id', $request->user()->id)
                ->orderBy('name')
                ->get(),
        ]);
    }

    public function store(Request $request)
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:150'],
            'unit' => ['nullable', 'string', 'max:10'],
        ]);

        $product = Product::create([
            'user_id' => $request->user()->id,
            'name' => $data['name'],
            'unit' => $data['unit'] ?? 'un',
        ]);

        return response()->json([
            'data' => $product,
            'message' => 'Produto criado com sucesso',
        ], 201);
    }
}
