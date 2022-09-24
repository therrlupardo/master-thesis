# Demo funkcjonalności dostarczanych przez Istio

1. Wymogiem zerowym jest posiadanie zainstalowanego dockera. Zalecany system operacyjny: Linux
2. Pierwszym krokiem jest utworzenie klastra Kubernetes oraz instalacja demo Istio (`./istio_setup.sh`)
3. Następnie w zależności od potrzeb można uruchamiać konfiguracje z `./istio-config`:
```bash!
kubectl apply -f ./istio-config/<nazwa-pliku>.yaml
```

Usunięcie konfiguracji:
```bash!
kubectl delete -f ./istio-config/<nazwa-pliku>.yaml
```

## Opis konfiguracji - routing
* Delay injection - pozwala na wprowadzenie sztucznych opóźnień do systemu, ale tylko dla użytkownika `test`.
* Fault injection - jak wyżej, tylko zamiast opóźnień system będzie rzucać błędami
* Timeout - połączenie delay injection z ubijaniem zapytań po upływie okreśonego czasu. Dokładniej, jeśli wylosuje się delay 15s, to po kilku sekundach zapytanie zostanie przerwane
* Traffic shift - konieczne odpalenie wcześniej `init_destination_rules.yaml`. Pozwala na rozprowadzenie ruchu sieciowego między różne wersje tego samego serwisu na podstawie określonej wagi. Użyteczne na przykład do Canary Deployment czy Blue/Green Deployment

## Opis konfiguracji - bezpieczeństwo
* przykład na wykorzystywanie mTLS w domyślnej konfiguracji
* przykład na korzystanie z tokenów JWT to uwierzytelnienia/autoryzacji. Zabezpieczenie konkretnych ścieżek na grupę itd
* włączenie logów dostępu do envoy: https://istio.io/latest/docs/tasks/observability/logs/access-log/ - można się pobawić w połączenie tego z jwt i logowaniem użytkownika. Jakaś krótka wiadomość, typu DateTime - url - code - user
