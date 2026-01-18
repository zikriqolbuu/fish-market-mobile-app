<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up()
    {
        Schema::table('fish_products', function (Blueprint $table) {
            // Menambah kolom image setelah kolom stock
            $table->string('image')->nullable()->after('stock');
        });
    }

    public function down()
    {
        Schema::table('fish_products', function (Blueprint $table) {
            $table->dropColumn('image');
        });
    }
};