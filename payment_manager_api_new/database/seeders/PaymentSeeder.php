<?php

namespace Database\Seeders;

use App\Models\Payment;
use App\Models\PaymentType;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Database\Seeder;

class PaymentSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $users = User::all();
        $paymentTypes = PaymentType::all();

        if ($users->isEmpty() || $paymentTypes->isEmpty()) {
            $this->command->warn('No users or payment types found. Please run UserSeeder and PaymentTypeSeeder first.');
            return;
        }

        $statuses = ['completed', 'pending', 'failed', 'cancelled'];
        $statusWeights = [70, 20, 8, 2]; // 70% completed, 20% pending, 8% failed, 2% cancelled

        foreach ($users as $user) {
            // Create 10-15 payments per user
            $paymentCount = rand(10, 15);
            
            for ($i = 0; $i < $paymentCount; $i++) {
                $paymentType = $paymentTypes->random();
                $status = $this->getWeightedRandomStatus($statuses, $statusWeights);
                
                // Create dates spread over the last 6 months
                $createdAt = Carbon::now()->subDays(rand(0, 180));
                $paymentDate = null;
                
                if ($status === 'completed') {
                    $paymentDate = $createdAt->copy()->addMinutes(rand(1, 60));
                }

                // Generate realistic amounts based on payment type
                $amount = $this->generateAmountByType($paymentType->slug);
                
                $payment = Payment::create([
                    'user_id' => $user->id,
                    'payment_type_id' => $paymentType->id,
                    'description' => $this->generateDescription($paymentType, $createdAt),
                    'amount' => $amount,
                    'status' => $status,
                    'payment_date' => $paymentDate,
                    'created_at' => $createdAt,
                    'updated_at' => $createdAt,
                ]);

                // Ne pas déduire du solde lors du seeding
                // Le solde initial dans UserSeeder est déjà net
            }
        }
    }

    /**
     * Get weighted random status.
     */
    private function getWeightedRandomStatus(array $statuses, array $weights): string
    {
        $totalWeight = array_sum($weights);
        $random = rand(1, $totalWeight);
        
        $currentWeight = 0;
        foreach ($statuses as $index => $status) {
            $currentWeight += $weights[$index];
            if ($random <= $currentWeight) {
                return $status;
            }
        }
        
        return $statuses[0];
    }

    /**
     * Generate realistic amounts based on payment type.
     */
    private function generateAmountByType(string $slug): float
    {
        switch ($slug) {
            case 'electricity':
                return rand(50000, 150000); // 50,000 - 150,000 FCFA
            case 'internet':
                return rand(15000, 45000); // 15,000 - 45,000 FCFA
            case 'water':
                return rand(10000, 40000); // 10,000 - 40,000 FCFA
            case 'rent':
                return rand(200000, 800000); // 200,000 - 800,000 FCFA
            case 'phone':
                return rand(5000, 25000); // 5,000 - 25,000 FCFA
            case 'gas':
                return rand(20000, 60000); // 20,000 - 60,000 FCFA
            case 'insurance':
                return rand(50000, 200000); // 50,000 - 200,000 FCFA
            default:
                return rand(10000, 100000); // 10,000 - 100,000 FCFA
        }
    }

    /**
     * Generate payment description.
     */
    private function generateDescription(PaymentType $paymentType, Carbon $date): string
    {
        $monthName = $date->locale('fr_FR')->monthName;
        $year = $date->year;
        
        $descriptions = [
            'electricity' => [
                "Facture électricité {$monthName} {$year}",
                "SENELEC {$monthName} {$year}",
                "Électricité résidentielle {$monthName}",
            ],
            'internet' => [
                "Abonnement internet {$monthName} {$year}",
                "Fibre optique {$monthName}",
                "Connexion ADSL {$monthName} {$year}",
            ],
            'water' => [
                "Facture d'eau {$monthName} {$year}",
                "SDE {$monthName} {$year}",
                "Consommation eau {$monthName}",
            ],
            'rent' => [
                "Loyer {$monthName} {$year}",
                "Location appartement {$monthName}",
                "Loyer mensuel {$monthName} {$year}",
            ],
            'phone' => [
                "Forfait téléphone {$monthName} {$year}",
                "Abonnement mobile {$monthName}",
                "Communication {$monthName} {$year}",
            ],
            'gas' => [
                "Bouteille de gaz {$monthName} {$year}",
                "Gaz domestique {$monthName}",
                "Recharge gaz {$monthName} {$year}",
            ],
            'insurance' => [
                "Assurance auto {$monthName} {$year}",
                "Prime d'assurance {$monthName}",
                "Assurance habitation {$monthName} {$year}",
            ],
            'other' => [
                "Paiement divers {$monthName} {$year}",
                "Service {$monthName}",
                "Frais {$monthName} {$year}",
            ],
        ];

        $typeDescriptions = $descriptions[$paymentType->slug] ?? $descriptions['other'];
        
        return $typeDescriptions[array_rand($typeDescriptions)];
    }
}