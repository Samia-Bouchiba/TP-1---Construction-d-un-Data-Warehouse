import pandas as pd
clients = pd.read_json('data/clients.json')
clients = pd.concat([clients, clients.iloc[[0]]], ignore_index=True)
print('Doublons :', clients.duplicated().sum())
assert clients['client_id'].is_unique, 'clients'
