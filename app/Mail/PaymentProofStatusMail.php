<?php

namespace App\Mail;

use App\Models\PaymentProof;
use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;
use Illuminate\Queue\SerializesModels;

class PaymentProofStatusMail extends Mailable
{
    use Queueable, SerializesModels;

    public PaymentProof $proof;
    public string $status;
    public ?string $notes;

    /**
     * Create a new message instance.
     */
    public function __construct(PaymentProof $proof, string $status, ?string $notes = null)
    {
        $this->proof = $proof->loadMissing(['restaurant', 'plan']);
        $this->status = strtolower($status);
        $this->notes = $notes;
    }

    /**
     * Get the message envelope.
     */
    public function envelope(): Envelope
    {
        $subject = $this->status === 'approved'
            ? '✅ Subscription Payment Approved & Renewed! - DineDesk POS'
            : '⚠️ Subscription Payment Update - Action Required';

        return new Envelope(
            subject: $subject,
        );
    }

    /**
     * Get the message content definition.
     */
    public function content(): Content
    {
        $restaurantName = htmlspecialchars($this->proof->restaurant?->name ?? 'Restaurant');
        $planName = htmlspecialchars($this->proof->plan?->name ?? 'Standard');
        $months = (int) $this->proof->months;
        $totalAmount = number_format((float)$this->proof->total_amount, 2);
        $isApproved = $this->status === 'approved';
        $notesHtml = $this->notes ? '<div style="background:#fff1f2; border:1px solid #fecdd3; padding:12px; border-radius:8px; margin-top:12px; color:#9f1239; font-size:13px;"><strong>Note from Admin:</strong> ' . htmlspecialchars($this->notes) . '</div>' : '';

        $statusHeader = $isApproved 
            ? '<h2 style="color: #16a34a; margin: 0; font-size: 24px; font-weight: 800;">Subscription Renewed!</h2>
               <p style="color: #64748b; font-size: 14px; margin-top: 4px;">Your payment has been verified & approved.</p>'
            : '<h2 style="color: #dc2626; margin: 0; font-size: 24px; font-weight: 800;">Payment Verification Update</h2>
               <p style="color: #64748b; font-size: 14px; margin-top: 4px;">Your payment proof could not be verified.</p>';

        $statusMsg = $isApproved
            ? '<p style="color: #334155; font-size: 14px; line-height: 1.5;">Great news! Your payment of <strong>$' . $totalAmount . '</strong> for <strong>' . $months . ' Month(s)</strong> of the <strong>' . $planName . '</strong> plan has been approved. Your full access to DineDesk POS has been restored.</p>'
            : '<p style="color: #334155; font-size: 14px; line-height: 1.5;">Your submitted payment proof for <strong>' . $months . ' Month(s)</strong> of <strong>' . $planName . '</strong> was rejected by the SaaS Administrator.</p>' . $notesHtml;

        return new Content(
            htmlString: '
                <div style="font-family: Arial, sans-serif; max-width: 580px; margin: 20px auto; padding: 25px; border: 1px solid #e2e8f0; border-radius: 16px; background-color: #ffffff;">
                    <div style="text-align: center; margin-bottom: 20px;">
                        ' . $statusHeader . '
                    </div>
                    
                    <div style="background-color: #f8fafc; border: 1px solid #e2e8f0; padding: 20px; border-radius: 12px; margin-bottom: 20px;">
                        ' . $statusMsg . '
                    </div>

                    <div style="text-align: center; margin: 25px 0;">
                        <a href="' . url('/dashboard') . '" style="background-color: #2563eb; color: #ffffff; padding: 12px 28px; text-decoration: none; border-radius: 10px; font-weight: bold; font-size: 14px; display: inline-block;">
                            Go to Restaurant Dashboard &rarr;
                        </a>
                    </div>

                    <hr style="border: none; border-top: 1px solid #f1f5f9; margin: 20px 0;" />
                    <p style="color: #94a3b8; font-size: 11px; text-align: center; margin: 0;">&copy; ' . date('Y') . ' DineDesk POS Platform. All rights reserved.</p>
                </div>
            '
        );
    }
}
