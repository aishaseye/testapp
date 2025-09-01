<?php

namespace App\Http\Controllers;

use App\Models\PaymentType;
use Illuminate\Http\JsonResponse;

class PaymentTypeController extends Controller
{
    /**
     * Display a listing of active payment types.
     */
    public function index(): JsonResponse
    {
        try {
            $paymentTypes = PaymentType::active()
                ->orderBy('name')
                ->get()
                ->map(function ($type) {
                    return [
                        'id' => $type->id,
                        'name' => $type->name,
                        'slug' => $type->slug,
                        'icon' => $type->icon,
                        'color' => $type->color,
                    ];
                });

            return response()->json([
                'success' => true,
                'data' => $paymentTypes,
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to retrieve payment types',
                'error' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Display the specified payment type.
     */
    public function show(PaymentType $paymentType): JsonResponse
    {
        try {
            return response()->json([
                'success' => true,
                'data' => [
                    'id' => $paymentType->id,
                    'name' => $paymentType->name,
                    'slug' => $paymentType->slug,
                    'icon' => $paymentType->icon,
                    'color' => $paymentType->color,
                    'is_active' => $paymentType->is_active,
                    'created_at' => $paymentType->created_at,
                ],
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to retrieve payment type',
                'error' => $e->getMessage(),
            ], 500);
        }
    }
}