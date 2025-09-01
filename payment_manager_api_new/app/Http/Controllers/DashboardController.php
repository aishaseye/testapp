<?php

namespace App\Http\Controllers;

use App\Models\Payment;
use App\Models\PaymentType;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Carbon\Carbon;

class DashboardController extends Controller
{
    /**
     * Get dashboard statistics and recent payments.
     */
    public function index(Request $request): JsonResponse
    {
        try {
            $user = auth()->user();
            
            // Get current month start and end
            $currentMonth = Carbon::now()->startOfMonth();
            $currentMonthEnd = Carbon::now()->endOfMonth();
            
            // Get basic stats
            $stats = [
                'balance' => $user->balance,
                'total_payments' => $user->payments()->count(),
                'payments_this_month' => $user->payments()
                    ->whereBetween('created_at', [$currentMonth, $currentMonthEnd])
                    ->count(),
                'total_spent' => $user->payments()
                    ->completed()
                    ->sum('amount'),
                'spent_this_month' => $user->payments()
                    ->completed()
                    ->whereBetween('created_at', [$currentMonth, $currentMonthEnd])
                    ->sum('amount'),
                'pending_payments' => $user->payments()
                    ->pending()
                    ->count(),
            ];
            
            // Get recent payments with payment types
            $recentPayments = $user->payments()
                ->with('paymentType')
                ->orderBy('created_at', 'desc')
                ->limit(10)
                ->get()
                ->map(function ($payment) {
                    return [
                        'id' => $payment->id,
                        'description' => $payment->description,
                        'amount' => $payment->amount,
                        'status' => $payment->status,
                        'reference' => $payment->reference,
                        'payment_date' => $payment->payment_date,
                        'created_at' => $payment->created_at,
                        'payment_type' => [
                            'id' => $payment->paymentType->id,
                            'name' => $payment->paymentType->name,
                            'slug' => $payment->paymentType->slug,
                            'icon' => $payment->paymentType->icon,
                            'color' => $payment->paymentType->color,
                        ],
                    ];
                });
            
            // Get monthly spending data (last 6 months)
            $monthlySpending = [];
            for ($i = 5; $i >= 0; $i--) {
                $month = Carbon::now()->subMonths($i);
                $monthStart = $month->copy()->startOfMonth();
                $monthEnd = $month->copy()->endOfMonth();
                
                $spending = $user->payments()
                    ->completed()
                    ->whereBetween('created_at', [$monthStart, $monthEnd])
                    ->sum('amount');
                
                $monthlySpending[] = [
                    'month' => $month->format('Y-m'),
                    'month_name' => $month->format('M Y'),
                    'amount' => $spending,
                ];
            }
            
            // Get payment type breakdown
            $paymentTypeBreakdown = PaymentType::active()
                ->withCount(['payments as payments_count' => function ($query) use ($user) {
                    $query->where('user_id', $user->id);
                }])
                ->withSum(['payments as total_amount' => function ($query) use ($user) {
                    $query->where('user_id', $user->id)->where('status', 'completed');
                }], 'amount')
                ->get()
                ->map(function ($type) {
                    return [
                        'id' => $type->id,
                        'name' => $type->name,
                        'slug' => $type->slug,
                        'icon' => $type->icon,
                        'color' => $type->color,
                        'payments_count' => $type->payments_count ?? 0,
                        'total_amount' => $type->total_amount ?? 0,
                    ];
                });

            return response()->json([
                'success' => true,
                'data' => [
                    'stats' => $stats,
                    'recent_payments' => $recentPayments,
                    'monthly_spending' => $monthlySpending,
                    'payment_type_breakdown' => $paymentTypeBreakdown,
                ],
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to load dashboard data',
                'error' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Get user balance.
     */
    public function balance(): JsonResponse
    {
        try {
            $user = auth()->user();
            
            return response()->json([
                'success' => true,
                'balance' => $user->balance,
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to get balance',
                'error' => $e->getMessage(),
            ], 500);
        }
    }
}