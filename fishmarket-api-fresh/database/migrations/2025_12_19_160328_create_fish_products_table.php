<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void
    {
        Schema::create('fish_products', function (Blueprint $table) {
            $table->id();
            $table->string('name', 120);
            $table->integer('price');
            $table->integer('stock');
            $table->string('unit', 20)->default('kg');
            $table->string('image_url', 500)->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('fish_products');
    }
};
