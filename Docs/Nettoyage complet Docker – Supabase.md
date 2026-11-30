# Nettoyage complet Docker – Supabase

Projet : `LaVieQuiBouscule`

Ce guide permet d'arrêter et de supprimer complètement l'environnement Docker local de Supabase.

**Environnement : Windows CMD (Invite de commandes)**

## 1. Arrêter tous les containers du projet

cmd

```
for /f %i in ('docker ps -q --filter "name=LaVieQuiBouscule"') do docker stop %i
```

## 2. Vérifier les containers

cmd

```
docker ps -a --filter "name=LaVieQuiBouscule"
```

## 3. Supprimer tous les containers du projet

cmd

```
for /f %i in ('docker ps -aq --filter "name=LaVieQuiBouscule"') do docker rm -f %i
```

## 4. Vérifier la suppression des containers

cmd

```
docker ps -a --filter "name=LaVieQuiBouscule"
```

Le résultat doit être vide.

## 5. Lister les volumes Docker

cmd

```
docker volume ls
```

## 6. Supprimer les volumes Supabase

cmd

```
docker volume rm supabase_db_LaVieQuiBouscule supabase_storage_LaVieQuiBouscule
```

Attention : cette opération supprime définitivement les données PostgreSQL et les fichiers Storage.

## 7. Vérifier les volumes

cmd

```
docker volume ls
```

## 8. Supprimer le réseau Docker Supabase

cmd

```
docker network rm supabase_network_LaVieQuiBouscule
```

## 9. Vérifier les réseaux

cmd

```
docker network ls
```

## 10. Vérification finale

cmd

```
docker ps -a
docker volume ls
docker network ls
```

## Résultat attendu

L'environnement Docker local du projet Supabase est supprimé :

- [x] Containers Supabase supprimés
- [x] Volume PostgreSQL supprimé
- [x] Volume Storage supprimé
- [x] Réseau Docker supprimé

## Relancer Supabase ultérieurement

Depuis le dossier du projet :

cmd

```
supabase start
```

Docker recréera les containers, volumes et réseaux nécessaires.

**Remarque :** les images Docker restent présentes sur la machine. Les fichiers de configuration locaux du projet ne sont pas supprimés non plus.