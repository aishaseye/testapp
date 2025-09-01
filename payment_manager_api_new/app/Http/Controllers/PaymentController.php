<?php

namespace App\Http\Controllers;

use App\Models\Payment;
use App\Models\PaymentType;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Validator;
use Carbon\Carbon;

class PaymentController extends Controller
{
    /**
     * Display a listing of payments with optional filters.
     */
    public function index(Request $request): JsonResponse
    {
        try {
            $user = auth()->user();
            
            $query = $user->payments()->with('paymentType');
            
            // Apply filters
            if ($request->has('status') && !empty($request->status)) {
                $query->where('status', $request->status);
            }
            
            if ($request->has('payment_type_id') && !empty($request->payment_type_id)) {
                $query->where('payment_type_id', $request->payment_type_id);
            }
            
            // Date filters
            if ($request->has('start_date') && !empty($request->start_date)) {
                $query->whereDate('created_at', '>=', $request->start_date);
            }
            
            if ($request->has('end_date') && !empty($request->end_date)) {
                $query->whereDate('created_at', '<=', $request->end_date);
            }
            
            if ($request->has('month') && !empty($request->month)) {
                $query->byMonth($request->month, $request->year ?? date('Y'));
            }
            
            if ($request->has('year') && !empty($request->year)) {
                $query->byYear($request->year);
            }
            
            // Search by description
            if ($request->has('search') && !empty($request->search)) {
                $query->where('description', 'like', '%' . $request->search . '%');
            }
            
            // Pagination
            $perPage = $request->get('per_page', 15);
            $payments = $query->orderBy('created_at', 'desc')->paginate($perPage);
            
            // Transform the data
            $payments->getCollection()->transform(function ($payment) {
                return [
                    'id' => $payment->id,
                    'description' => $payment->description,
                    'amount' => $payment->amount,
                    'status' => $payment->status,
                    'reference' => $payment->reference,
                    'attachment_path' => $payment->attachment_path ? url('storage/' . $payment->attachment_path) : null,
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
            
            return response()->json([
                'success' => true,
                'data' => $payments,
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to retrieve payments',
                'error' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Store a newly created payment.
     */
    public function store(Request $request): JsonResponse
    {
        $validator = Validator::make($request->all(), [
            'payment_type_id' => 'required|exists:payment_types,id',
            'description' => 'required|string|max:255',
            'amount' => 'required|numeric|min:0.01',
            'attachment' => 'nullable|file|mimes:pdf,jpg,jpeg,png|max:2048',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'errors' => $validator->errors(),
            ], 422);
        }

        try {
            $user = auth()->user();
            
            // Check if user has sufficient balance
            if (!$user->hasSufficientBalance($request->amount)) {
                return response()->json([
                    'success' => false,
                    'message' => 'Insufficient balance',
                ], 400);
            }

            // Handle file upload if present
            $attachmentPath = null;
            if ($request->hasFile('attachment')) {
                $file = $request->file('attachment');
                $filename = time() . '_' . $file->getClientOriginalName();
                $attachmentPath = $file->storeAs('payments', $filename, 'public');
            }

            // Create payment
            $payment = Payment::create([
                'user_id' => $user->id,
                'payment_type_id' => $request->payment_type_id,
                'description' => $request->description,
                'amount' => $request->amount,
                'attachment_path' => $attachmentPath,
                'status' => 'pending',
                'metadata' => $request->metadata ?? null,
            ]);

            // Simulate payment processing (mock API)
            $this->simulatePaymentProcessing($payment);

            // Load payment with relations
            $payment->load('paymentType');

            return response()->json([
                'success' => true,
                'message' => 'Payment initiated successfully',
                'data' => [
                    'id' => $payment->id,
                    'description' => $payment->description,
                    'amount' => $payment->amount,
                    'status' => $payment->status,
                    'reference' => $payment->reference,
                    'attachment_path' => $payment->attachment_path ? url('storage/' . $payment->attachment_path) : null,
                    'payment_date' => $payment->payment_date,
                    'created_at' => $payment->created_at,
                    'payment_type' => [
                        'id' => $payment->paymentType->id,
                        'name' => $payment->paymentType->name,
                        'slug' => $payment->paymentType->slug,
                        'icon' => $payment->paymentType->icon,
                        'color' => $payment->paymentType->color,
                    ],
                ],
            ], 201);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Payment creation failed',
                'error' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Display the specified payment.
     */
    public function show(Payment $payment): JsonResponse
    {
        try {
            // Check if payment belongs to authenticated user
            if ($payment->user_id !== auth()->id()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Payment not found',
                ], 404);
            }

            $payment->load('paymentType');

            return response()->json([
                'success' => true,
                'data' => [
                    'id' => $payment->id,
                    'description' => $payment->description,
                    'amount' => $payment->amount,
                    'status' => $payment->status,
                    'reference' => $payment->reference,
                    'attachment_path' => $payment->attachment_path ? url('storage/' . $payment->attachment_path) : null,
                    'metadata' => $payment->metadata,
                    'payment_date' => $payment->payment_date,
                    'created_at' => $payment->created_at,
                    'updated_at' => $payment->updated_at,
                    'payment_type' => [
                        'id' => $payment->paymentType->id,
                        'name' => $payment->paymentType->name,
                        'slug' => $payment->paymentType->slug,
                        'icon' => $payment->paymentType->icon,
                        'color' => $payment->paymentType->color,
                    ],
                ],
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to retrieve payment',
                'error' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Cancel a payment.
     */
    public function cancel(Payment $payment): JsonResponse
    {
        try {
            // Check if payment belongs to authenticated user
            if ($payment->user_id !== auth()->id()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Payment not found',
                ], 404);
            }

            // Only pending payments can be cancelled
            if (!$payment->isPending()) {
                return response()->json([
                    'success' => false,
                    'message' => 'Only pending payments can be cancelled',
                ], 400);
            }

            $payment->markAsCancelled();

            return response()->json([
                'success' => true,
                'message' => 'Payment cancelled successfully',
                'data' => [
                    'id' => $payment->id,
                    'status' => $payment->status,
                    'updated_at' => $payment->updated_at,
                ],
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Failed to cancel payment',
                'error' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Simulate payment processing (mock API).
     * In a real application, this would be replaced with actual payment gateway integration.
     */
    private function simulatePaymentProcessing(Payment $payment): void
    {
        // Simulate a delay (in real app, this would be async)
        // 90% success rate, 10% failure rate for demonstration
        $success = rand(1, 10) <= 9;

        if ($success) {
            $payment->markAsCompleted();
            // Deduct amount from user balance
            $payment->user->updateBalance($payment->amount, 'subtract');
        } else {
            $payment->markAsFailed();
        }
    }
}