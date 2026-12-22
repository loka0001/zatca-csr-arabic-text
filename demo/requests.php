<?php
// Generates nine certificate requests with the library and prints one JSON line for each:
// three ZATCA templates, and English, Arabic or mixed text in the three free-text fields.
// Everything is synthetic and nothing is sent anywhere.
require $argv[1] . '/vendor/autoload.php';

use Salla\ZATCA\GenerateCSR;
use Salla\ZATCA\Models\CSRRequest;

$texts = [
    'English' => ['solution' => 'Store', 'location' => 'RRRD2929', 'industry' => 'Retail'],
    'Arabic' => ['solution' => 'متجر', 'location' => 'حي العليا الرياض', 'industry' => 'تجارة التجزئة'],
    'Mixed' => ['solution' => 'Store متجر', 'location' => 'RRRD2929 الرياض', 'industry' => 'Retail تجزئة'],
];
if (($argv[2] ?? '') === 'spaces') {
    $texts = ['Outer spaces' => ['solution' => 'Store', 'location' => 'RRRD2929', 'industry' => ' Retail ']];
}

foreach (['production' => CSRRequest::PRODUCTION, 'simulation' => CSRRequest::SIMULATION, 'sandbox' => CSRRequest::SANDBOX] as $template => $env) {
    foreach ($texts as $kind => $text) {
        $request = CSRRequest::make()
            ->setUID('311111111101113')
            ->setSerialNumber($text['solution'], 'v1', '0001')
            ->setCommonName('Demo')
            ->setCountryName('SA')
            ->setOrganizationName('Demo')
            ->setOrganizationalUnitName('Demo Branch')
            ->setRegisteredAddress($text['location'])
            ->setInvoiceType(true, true)
            ->setCurrentZatcaEnv($env)
            ->setBusinessCategory($text['industry']);

        echo json_encode([
            'template' => $template,
            'kind' => $kind,
            'sent' => [
                'serial' => "1-{$text['solution']}|2-v1|3-0001",
                'location' => $text['location'],
                'industry' => $text['industry'],
            ],
            'pem' => GenerateCSR::fromRequest($request)->initialize()->generate()->getCsrContent(),
        ], JSON_THROW_ON_ERROR | JSON_UNESCAPED_UNICODE), "\n";
    }
}
