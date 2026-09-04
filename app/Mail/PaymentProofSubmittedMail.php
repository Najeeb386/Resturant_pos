<?php

namespace App\Mail;

use App\Models\PaymentProof;
use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;
use Illuminate\Queue\SerializesModels;

class PaymentProofSubmittedMail extends Mailable
{
    use Queueable, SerializesModels;

    public PaymentProof $proof;

    /**
     * Create a new message instance.
     */
    public function __construct(PaymentProof $proof)
    {
        $this->proof = $proof->loadMissing(['restaurant', 'plan']);
    }

    /**
     * Get the message envelope.
     */
    public function envelope(): Envelope
    {
        return new Envelope(
            subject: '🔔 New Subscription Payment Proof Submitted - ' . ($this->proof->restaurant?->name ?? 'Restaurant'),
        );
    }

    /**
     * Get the message content definition.
     */
    public function content(): Content
    {
        $restaurantName = htmlspecialchars($this->proof->restaurant?->name ?? 'N/A');
        $restaurantEmail = htmlspecialchars($this->proof->restaurant?->email ?? 'N/A');
        $planName = htmlspecialchars($this->proof->plan?->name ?? 'Standard');
        $months = (int) $this->proof->months;
        $totalAmount = number_format((float)$this->proof->total_amount, 2);
        $submittedAt = $this->proof->submitted_at ? $this->proof->submitted_at->format('M d, Y - h:i A') : date('M d, Y - h:i A');

        return new Content(
            htmlString: '
                <div style="font-family: Arial, sans-serif; max-width: 580px; margin: 20px auto; padding: 25px; border: 1px solid #e2e8f0; border-radius: 16px; background-color: #ffffff;">
                    <div style="text-align: center; margin-bottom: 20px;">
                        <h2 style="color: #2563eb; margin: 0; font-size: 24px; font-weight: 800;">DineDesk SaaS Admin</h2>
                        <p style="color: #64748b; font-size: 14px; margin-top: 4px;">New Subscription Payment Verification Required</p>
                    </div>
                    
                    <div style="background-color: #f8fafc; border: 1px solid #e2e8f0; padding: 20px; border-radius: 12px; margin-bottom: 20px;">
                        <h3 style="margin-top: 0; color: #0f172a; font-size: 16px;">Payment Submission Details:</h3>
                        <table style="width: 100%; font-size: 14px; color: #334155; border-collapse: collapse;">
                            <tr>
                                <td style="padding: 6px 0; font-weight: bold; width: 140px;">Restaurant:</td>
                                <td style="padding: 6px 0;">' . $restaurantName . '</td>
                            </tr>
                            <tr>
                                <td style="padding: 6px 0; font-weight: bold;">Contact Email:</td>
                                <td style="padding: 6px 0;">' . $restaurantEmail . '</td>
                            </tr>
                            <tr>
                                <td style="padding: 6px 0; font-weight: bold;">Plan Name:</td>
                                <td style="padding: 6px 0;">' . $planName . '</td>
                            </tr>
                            <tr>
                                <td style="padding: 6px 0; font-weight: bold;">Duration:</td>
                                <td style="padding: 6px 0;">' . $months . ' Month(s)</td>
                            </tr>
                            <tr>
                                <td style="padding: 6px 0; font-weight: bold;">Total Amount:</td>
                                <td style="padding: 6px 0; font-weight: bold; color: #16a34a;">$' . $totalAmount . '</td>
                            </tr>
                            <tr>
                                <td style="padding: 6px 0; font-weight: bold;">Submitted At:</td>
                                <td style="padding: 6px 0;">' . $submittedAt . '</td>
                            </tr>
                        </table>
                    </div>

                    <p style="color: #475569; font-size: 14px; line-height: 1.5;">
                        The restaurant owner has uploaded a payment receipt screenshot. Please log in to your SaaS Super Admin portal to inspect the proof image and approve or reject the subscription renewal.
                    </p>

                    <div style="text-align: center; margin: 25px 0;">
                        <a href="' . url('/admin/payment-verifications') . '" style="background-color: #2563eb; color: #ffffff; padding: 12px 28px; text-decoration: none; border-radius: 10px; font-weight: bold; font-size: 14px; display: inline-block;">
                            View Payment Verifications Portal &rarr;
                        </a>
                    </div>

                    <hr style="border: none; border-top: 1px solid #f1f5f9; margin: 20px 0;" />
                    <p style="color: #94a3b8; font-size: 11px; text-align: center; margin: 0;">&copy; ' . date('Y') . ' DineDesk POS Platform Admin. All rights reserved.</p>
                </div>
            '
        );
    }
}
