<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class MarketProduct extends Model
{
    protected $fillable = ['user_id','market_id','product_id','price'];

public function product() {
    return $this->belongsTo(\App\Models\Product::class);
}

}
