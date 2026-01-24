<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\MarketController;
use App\Http\Controllers\Api\ProductController;
use App\Http\Controllers\Api\MarketPriceController;
use App\Http\Controllers\Api\PurchaseController;




    Route::prefix('auth')->group(function () {
    Route::post('register', [AuthController::class, 'register']);
    Route::post('login', [AuthController::class, 'login']);

    Route::middleware('auth:sanctum')->group(function () {
    Route::post('logout', [AuthController::class, 'logout']);
    Route::get('me', [AuthController::class, 'me']);

    });
});

Route::middleware('auth:sanctum')->group(function () {
    Route::apiResource('markets', MarketController::class);
    // próximos: categories, products, purchases...
});

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/markets', [MarketController::class, 'index']);
    Route::post('/markets', [MarketController::class, 'store']);
});

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/products', [ProductController::class, 'index']);
    Route::post('/products', [ProductController::class, 'store']);

    Route::get('/markets/{marketId}/prices', [MarketPriceController::class, 'index']);
    Route::post('/markets/{marketId}/prices', [MarketPriceController::class, 'upsert']);

    Route::post('/purchases', [PurchaseController::class, 'store']);
});



