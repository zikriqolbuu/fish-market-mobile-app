<?php

use GuzzleHttp\Client;

function sendNotificationToAdmin($title, $body)
{
    $client = new Client();

    $client->post('https://fcm.googleapis.com/fcm/send', [
        'headers' => [
            'Authorization' => 'key=' . env('FCM_SERVER_KEY'),
            'Content-Type' => 'application/json',
        ],
        'json' => [
            'to' => '/topics/admin',
            'notification' => [
                'title' => $title,
                'body' => $body,
            ],
        ],
    ]);
}
