-- Фильтры создания и запуска служб Systemd

function filter(event)
    auid = event:get ('AuditAUID')
    key = event:get ('AuditKey')
    name_serv = event:get ('NameServ')
    check_status = event:get ('StatusExecution') 
    operation = event:get('NameOperation')
    if (auid ~= 4294967295) and (key == 'systemd-units') and (check_status == 'yes') and (operation == 'CREATE') then
        return {name_serv=name_serv, auid=auid}
    end
end

function filter(event)
    auid = event:get ('AuditAUID')
    key = event:get ('AuditKey')
    name_serv = event:get ('NameServ')
    check_status = event:get ('StatusExecution') 
    operation = event:get('NameOperation')
    if (auid ~= 4294967295) and (key == 'sys') and (check_status == 'yes') and ((operation == 'start') or (operation =='enable')) then
        return {name_serv=name_serv, auid=auid}
    end
end

-- Директория «Обнаружение T1543.002»

ID: 43ts44qv6
Children:
 -   Filter: T1543.002 (Create)
     ParentID: 43ts44qv6
     ID: h17yeskso
     Variables:
         Name: auld_create
         Expression: auid
      -  Name: name_serv_create
         Expression: name_serv
Type: Filter
Forking: true
- Filter: T1543.002 (Start)
ParentID: 43ts44qv6
Expression: vars.auld_create == ep.auid && vars.name_serv_create == ep.name_serv
ID: zyoci505z
Type: Filter
PositiveWaitMinutes: 10
