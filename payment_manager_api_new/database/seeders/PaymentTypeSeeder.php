<?php

namespace Database\Seeders;

use App\Models\PaymentType;
use Illuminate\Database\Seeder;

class PaymentTypeSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $paymentTypes = [
            [
                'name' => 'Électricité',
                'slug' => 'electricity',
                'icon' => 'electrical_services',
                'color' => '#FF9800',
                'is_active' => true,
            ],
            [
                'name' => 'Internet',
                'slug' => 'internet',
                'icon' => 'wifi',
                'color' => '#9C27B0',
                'is_active' => true,
            ],
            [
                'name' => 'Eau',
                'slug' => 'water',
                'icon' => 'water_drop',
                'color' => '#2196F3',
                'is_active' => true,
            ],
            [
                'name' => 'Loyer',
                'slug' => 'rent',
                'icon' => 'home',
                'color' => '#4CAF50',
                'is_active' => true,
            ],
            [
                'name' => 'Téléphone',
                'slug' => 'phone',
                'icon' => 'phone',
                'color' => '#607D8B',
                'is_active' => true,
            ],
            [
                'name' => 'Gaz',
                'slug' => 'gas',
                'icon' => 'local_gas_station',
                'color' => '#795548',
                'is_active' => true,
            ],
            [
                'name' => 'Assurance',
                'slug' => 'insurance',
                'icon' => 'security',
                'color' => '#E91E63',
                'is_active' => true,
            ],
            [
                'name' => 'Autre',
                'slug' => 'other',
                'icon' => 'payment',
                'color' => '#757575',
                'is_active' => true,
            ],
        ];

        foreach ($paymentTypes as $type) {
            PaymentType::updateOrCreate(
                ['slug' => $type['slug']],
                $type
            );
        }
    }
}