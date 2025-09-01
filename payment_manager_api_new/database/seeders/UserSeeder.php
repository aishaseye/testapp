<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class UserSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        // Create test users
        $users = [
            [
                'name' => 'Amadou Diallo',
                'email' => 'amadou@example.com',
                'password' => Hash::make('password123'),
                'balance' => 750000.00, // 750,000 FCFA
            ],
            [
                'name' => 'Fatou Sall',
                'email' => 'fatou@example.com',
                'password' => Hash::make('password123'),
                'balance' => 500000.00, // 500,000 FCFA
            ],
            [
                'name' => 'Ousmane Ba',
                'email' => 'ousmane@example.com',
                'password' => Hash::make('password123'),
                'balance' => 1000000.00, // 1,000,000 FCFA
            ],
            [
                'name' => 'John Doe',
                'email' => 'john@example.com',
                'password' => Hash::make('password123'),
                'balance' => 300000.00, // 300,000 FCFA
            ],
        ];

        foreach ($users as $userData) {
            User::updateOrCreate(
                ['email' => $userData['email']],
                $userData
            );
        }
    }
}