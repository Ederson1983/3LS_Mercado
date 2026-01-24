<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Market;
use Illuminate\Http\Request;

class MarketController extends Controller
{
    public function index(Request $request) {
        return response()->json([
            'data' => Market::where('user_id', $request->user()->id)
                ->orderBy('name')
                ->get(),
        ]);
    }

    public function store(Request $request) {
        $data = $request->validate([
            'name' => ['required','string','max:150'],
            'address' => ['nullable','string','max:255'],
        ]);

        $market = Market::create([
            'user_id' => $request->user()->id,
            'name' => $data['name'],
            'address' => $data['address'] ?? null,
        ]);

          return response()->json([
            'data' => $market,
            'message' => 'Mercado criado com sucesso',
        ], 201);
    }

    public function update(Request $request, Market $market) {
        abort_unless($market->user_id === $request->user()->id, 403);

        $data = $request->validate([
            'name' => ['required','string','max:150'],
            'address' => ['nullable','string','max:255'],
        ]);

        $market->update($data);

        return response()->json(['data' => $market]);
    }

    public function destroy(Request $request, Market $market) {
        abort_unless($market->user_id === $request->user()->id, 403);
        $market->delete();
        return response()->json(['message' => 'Removido']);
    }
}
